import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

class ProjectSdkService {
  ProjectSdkService(this._database, this._client, this._logger);

  static const flutter = 'flutter';
  static const dart = 'dart';
  static final _flutterUri = Uri.https(
    'storage.googleapis.com',
    '/flutter_infra_release/releases/releases_linux.json',
  );
  static final _dartUri = Uri.https(
    'storage.googleapis.com',
    '/dart-archive/channels/stable/release/latest/VERSION',
  );

  final FavoritesDatabase _database;
  final http.Client _client;
  final AppLogger _logger;
  Future<void>? _inFlight;

  Future<void> refresh({bool force = false}) =>
      _inFlight ??= _refresh(force).whenComplete(() => _inFlight = null);

  Future<void> _refresh(bool force) async {
    final table = _database.projectSdkFeeds;
    final existing = await _database.select(table).get();
    final now = DateTime.now().toUtc();
    await Future.wait([
      for (final name in [flutter, dart])
        if (force ||
            !existing.any(
              (feed) =>
                  feed.name == name &&
                  now.difference(feed.checkedAt) < const Duration(hours: 12),
            ))
          _fetch(name, table, now),
    ]);
  }

  Future<void> _fetch(
    String name,
    $ProjectSdkFeedsTable table,
    DateTime now,
  ) async {
    _logger.record(LogEvent.projectSdkCheck, LogOutcome.started);
    try {
      final abort = Completer<void>();
      final request = http.AbortableRequest(
        'GET',
        name == flutter ? _flutterUri : _dartUri,
        abortTrigger: abort.future,
      );
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(
            const Duration(seconds: 7),
            onTimeout: () {
              abort.complete();
              throw TimeoutException('SDK metadata request');
            },
          );
      if (response.statusCode != 200) {
        throw const FormatException('SDK metadata unavailable');
      }
      final metadata = jsonDecode(response.body) as Map;
      final selected = name == flutter ? _flutterRelease(metadata) : metadata;
      final version = parsePubVersion(selected['version'] as String?);
      final bundled = parsePubVersion(selected['dart_sdk_version'] as String?);
      if (version == null ||
          version.isPreRelease ||
          (name == flutter && (bundled == null || bundled.isPreRelease))) {
        throw const FormatException('Invalid SDK release');
      }
      await _database
          .into(table)
          .insertOnConflictUpdate(
            ProjectSdkFeedsCompanion.insert(
              name: name,
              version: version.toString(),
              bundledDart: Value(bundled?.toString()),
              checkedAt: now,
              stale: const Value(false),
            ),
          );
      _logger.record(LogEvent.projectSdkCheck, LogOutcome.succeeded);
    } catch (_) {
      await (_database.update(table)..where((row) => row.name.equals(name)))
          .write(const ProjectSdkFeedsCompanion(stale: Value(true)));
      _logger.record(
        LogEvent.projectSdkCheck,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
    }
  }

  Map _flutterRelease(Map data) {
    final current = data['current_release'] as Map;
    return (data['releases'] as List).whereType<Map>().firstWhere(
      (release) =>
          release['hash'] == current['stable'] &&
          release['channel'] == 'stable',
    );
  }
}
