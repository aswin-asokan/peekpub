import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';
import 'package:trelza_peekpub/core/logging/log_store_native.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';

void main() {
  late Directory directory;
  late FileLogStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('peekpub-logs-test-');
    store = FileLogStore(() async => directory);
  });

  tearDown(() async => directory.delete(recursive: true));

  test(
    'serializes writes, rotates at UTC midnight and keeps five daily files',
    () async {
      DateTime now = DateTime.utc(2026, 12, 1, 23, 59, 59);
      final logger = AppLogger(store, now: () => now);
      await File.fromUri(directory.uri.resolve('unrelated.log'))
          .writeAsString('untouched');

      for (var day = 1; day <= 6; day++) {
        now = DateTime.utc(2026, 12, day);
        for (var index = 0; index < 4; index++) {
          logger.record(LogEvent.browse, LogOutcome.succeeded);
        }
      }

      final export = await logger.snapshot();
      final days = await store.days()
        ..sort();
      expect(days, [
        '2026-12-02',
        '2026-12-03',
        '2026-12-04',
        '2026-12-05',
        '2026-12-06',
      ]);
      expect(export.trim().split('\n'), hasLength(20));
      expect(export, contains('2026-12-02 00:00:00.000Z'));
      expect(export, isNot(contains('2026-12-01')));
      expect(
        await File.fromUri(directory.uri.resolve('unrelated.log'))
            .readAsString(),
        'untouched',
      );
    },
  );

  test(
    'prunes on startup and appends to the active file after a restart',
    () async {
      for (var day = 1; day <= 6; day++) {
        await store.append('2026-12-0$day', 'existing entry $day\n');
      }
      final logger = AppLogger(store, now: () => DateTime.utc(2026, 12, 6, 15));
      logger.record(LogEvent.startup, LogOutcome.started);
      final snapshot = await logger.snapshot();
      expect(await store.days(), hasLength(5));
      expect(snapshot, contains('existing entry 6\n2026-12-06'));
      expect(snapshot, isNot(contains('existing entry 1')));
      expect(snapshot, contains('Startup:'));
    },
  );

  test(
    'uses safe categories and does not log search input, payloads or errors',
    () async {
      final console = <String?>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => console.add(message);
      addTearDown(() => debugPrint = original);
      final logger = AppLogger(store);
      const query = 'alice@example.test access_token=secret-query';
      const package = 'private-package-name';
      final client = MockClient((request) async {
        if (request.url.path == '/api/search') {
          return request.url.queryParameters.containsKey('q')
              ? http.Response(
                  'private-response-body',
                  429,
                  headers: {'retry-after': '60'},
                )
              : http.Response('{"packages":[]}', 200);
        }
        if (request.url.path == '/api/packages') {
          return http.Response('{"packages":[]}', 200);
        }
        throw http.ClientException('secret-header=private-value', request.url);
      });
      addTearDown(client.close);
      await PackageService(
        client,
        logger: logger,
      ).fetchPackages(searchQuery: query);
      await PubDevService(client, logger: logger).fetchPackageInfo(package);
      await PackageService(
        client,
        logger: logger,
      ).fetchPackages(searchQuery: '');

      final logs = await logger.snapshot();
      expect(console.join('\n'), logs.trimRight());
      expect(logs, contains(' WARN '));
      expect(logs, contains(' ERROR '));
      expect(logs, contains('Network failure [1]: GET /api/search (429)'));
      expect(
        logs,
        contains('Network failure [2]: GET /api/packages/{package}'),
      );
      expect(
        logs,
        matches(
          r'INFO  Network success \[3\]: GET /api/packages \(200\) \d+ms',
        ),
      );
      for (final value in [
        'alice@example.test',
        'secret-query',
        'private-package-name',
        'private-response-body',
        'private-value',
        'https://pub.dev',
      ]) {
        expect(logs, isNot(contains(value)));
      }
    },
  );

  test(
    'falls back to a bounded recent buffer when storage is unavailable',
    () async {
      final original = debugPrint;
      debugPrint = (_, {wrapWidth}) {};
      addTearDown(() => debugPrint = original);
      final logger = AppLogger(
        _UnavailableLogStore(),
        now: () => DateTime.utc(2026, 12, 7),
      );
      logger.record(LogEvent.startup, LogOutcome.started);
      for (var i = 0; i < 1000; i++) {
        logger.record(LogEvent.appResumed, LogOutcome.succeeded);
      }
      final snapshot = await logger.snapshot();
      final lines = snapshot.trimRight().split('\n');
      expect(lines, hasLength(1000));
      expect(lines.first, contains('App resumed:'));
      expect(snapshot, isNot(contains('Startup:')));
      expect(snapshot, isNot(contains('private storage error')));
    },
  );

  test('exports only the retained snapshot and handles a cancelled or failed picker', () async {
    final platform = _SavePicker();
    final original = FilePickerPlatform.instance;
    FilePickerPlatform.instance = platform;
    addTearDown(() => FilePickerPlatform.instance = original);
    final logger = AppLogger(store);
    final exporter = LogExporter(logger);

    expect(await exporter.save(title: 'Export logs'), LogExportResult.empty);
    expect(platform.calls, 0);

    logger.record(LogEvent.startup, LogOutcome.succeeded);
    final snapshot = await logger.snapshot();
    final saved = <Uri>[];
    expect(
      await exporter.save(title: 'Export logs', onSaved: saved.add),
      LogExportResult.saved,
    );
    expect(saved, [platform.destination]);
    expect(platform.calls, 1);
    expect(
      platform.fileName,
      matches(r'^peekpub-logs-\d{4}-\d{2}-\d{2}\.log$'),
    );
    expect(platform.contents, snapshot);

    platform.destination = null;
    expect(
      await exporter.save(title: 'Export logs', onSaved: saved.add),
      LogExportResult.cancelled,
    );
    platform.fail = true;
    expect(
      await exporter.save(title: 'Export logs', onSaved: saved.add),
      LogExportResult.failed,
    );
    expect(saved, hasLength(1));
    final logs = await logger.snapshot();
    expect(logs, contains('Export logs: cancelled'));
    expect(logs, contains('Export logs: failed'));
    expect(logs, isNot(contains('secret destination path')));
  });
}

class _UnavailableLogStore implements LogStore {
  @override
  Future<void> append(String day, String line) async =>
      throw const FileSystemException('private storage error');

  @override
  Future<List<String>> days() async =>
      throw const FileSystemException('private storage error');

  @override
  Future<String> read(String day) async =>
      throw const FileSystemException('private storage error');

  @override
  Future<void> delete(String day) async =>
      throw const FileSystemException('private storage error');
}

class _SavePicker extends FilePickerPlatform {
  int calls = 0;
  String? fileName;
  String? contents;
  Uri? destination = Uri.parse('content://private-authority/secret-path');
  bool fail = false;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    calls++;
    this.fileName = fileName;
    contents = utf8.decode(bytes);
    if (fail) throw StateError('secret destination path');
    return destination;
  }
}
