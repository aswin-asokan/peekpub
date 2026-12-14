import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';

import 'fake_log_store.dart';

void main() {
  late _Picker picker;
  late AppLogger logger;
  late FavoritesDatabase database;

  setUp(() {
    picker = _Picker();
    final original = FilePickerPlatform.instance;
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = original);
    logger = AppLogger(FakeLogStore());
    database = FavoritesDatabase(NativeDatabase.memory());
    addTearDown(database.close);
  });

  test(
    'exports portable versions and merges repeatedly without changing overlaps',
    () async {
      final savedAt = DateTime.utc(2026, 12, 7, 4);
      for (final name in ['shared_package', 'new_package']) {
        await database.addFavorite(
          SavedPackage(name: name, version: '1.2.3', savedAt: savedAt),
        );
      }
      final projects = ProjectsRepository(database, logger);
      final sharedProject = ProjectDraft(
        name: 'Shared App',
        members: [
          ProjectMember(
            name: 'shared_app',
            version: '1.0.0',
            dependencies: [ProjectDependency(name: 'http', version: '^1.2.0')],
          ),
        ],
      );
      final newProject = ProjectDraft(
        name: 'New App',
        iconPng: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
        ),
        members: [
          ProjectMember(
            name: 'new_app',
            version: '0.1.0',
            dependencies: [ProjectDependency(name: 'bloc', version: '^9.0.0')],
          ),
        ],
      );
      await projects.save(sharedProject);
      await projects.save(newProject);
      await database.setNotificationsEnabled(true);
      picker.destination = Uri.file('/tmp/peekpub-data.json');
      expect(
        await AppDataTransfer(
          database,
          logger,
          projects: projects,
        ).exportData('Export data'),
        DataTransferStatus.done,
      );
      expect(picker.fileName, 'peekpub-data.json');
      final exported = jsonDecode(utf8.decode(picker.exported!)) as Map;
      expect(
        exported.keys,
        unorderedEquals(['format', 'schemaVersion', 'favorites', 'projects']),
      );
      expect(exported['schemaVersion'], 2);

      final other = FavoritesDatabase(NativeDatabase.memory());
      addTearDown(other.close);
      final otherProjects = ProjectsRepository(other, logger);
      await other.addFavorite(
        SavedPackage(
          name: 'shared_package',
          version: '2.0.0',
          savedAt: savedAt,
        ),
      );
      await otherProjects.save(sharedProject);
      picker.selected = _MemoryFile(picker.exported!);
      final receiver = AppDataTransfer(other, logger, projects: otherProjects);
      expect(await receiver.importData('Import data'), (
        status: DataTransferStatus.done,
        added: 2,
        skipped: 2,
      ));
      expect(await receiver.importData('Import data'), (
        status: DataTransferStatus.done,
        added: 0,
        skipped: 4,
      ));
      final received = await other.loadFavorites();
      expect(received.map((entry) => entry.savedVersion), ['1.2.3', '2.0.0']);
      expect(received.first.savedAt.toUtc(), savedAt);
      final receivedProjects = await otherProjects.loadProjects();
      expect(receivedProjects.map((entry) => entry.draft.name), [
        'Shared App',
        'New App',
      ]);
      expect(receivedProjects.last.draft.iconPng, newProject.iconPng);
      final syncedPackages = await otherProjects.watchPackages().first;
      expect(
        syncedPackages.map((pkg) => pkg.name),
        unorderedEquals(['http', 'bloc']),
      );
      expect(await other.notificationsEnabled(), isFalse);
    },
  );

  test(
    'supports importing legacy version 1 backups without projects',
    () async {
      final transfer = AppDataTransfer(database, logger);
      picker.selected = _MemoryFile(
        _backup(1, [
          {
            'name': 'legacy_pkg',
            'savedVersion': '1.0.0',
            'savedAt': '2026-12-07T00:00:00Z',
          },
        ]),
      );
      expect(await transfer.importData('Import data'), (
        status: DataTransferStatus.done,
        added: 1,
        skipped: 0,
      ));
      expect((await database.loadFavorites()).single.name, 'legacy_pkg');
      expect(
        await ProjectsRepository(database, logger).loadProjects(),
        isEmpty,
      );
    },
  );

  test('cancellation and invalid files leave all data intact', () async {
    final projects = ProjectsRepository(database, logger);
    final transfer = AppDataTransfer(database, logger, projects: projects);
    await database.addFavorite(
      SavedPackage(
        name: 'existing',
        version: '1.0.0',
        savedAt: DateTime.utc(2026),
      ),
    );
    await projects.save(ProjectDraft(name: 'Existing Project'));
    expect(
      (await transfer.importData('Import data')).status,
      DataTransferStatus.cancelled,
    );
    expect(
      await transfer.exportData('Export data'),
      DataTransferStatus.cancelled,
    );
    expect(
      await AppDataTransfer(
        database,
        logger,
        projects: projects,
        useBrowserDownloads: true,
      ).exportData('Export data'),
      DataTransferStatus.downloadStarted,
    );

    final validFavorite = {
      'name': 'new_package',
      'savedVersion': '1.0.0',
      'savedAt': '2026-12-07T00:00:00Z',
    };
    final validProject = ProjectDraft(name: 'Valid Project').toJson();
    for (final file in [
      utf8.encode('not JSON'),
      _backup(3, [validFavorite], projects: [validProject]),
      _backup(2, [validFavorite]),
      _backup(
        2,
        [validFavorite],
        projects: [
          {'name': ''},
        ],
      ),
      _backup(
        2,
        [validFavorite],
        projects: [
          validProject,
          ProjectDraft(name: '').toJson(),
        ],
      ),
      _backup(1, [validFavorite, validFavorite]),
      _backup(1, [
        validFavorite,
        {...validFavorite, 'name': '../other'},
      ]),
      _backup(1, [
        validFavorite,
        {...validFavorite, 'name': 'other', 'savedAt': '2026-02-30T00:00:00Z'},
      ]),
      Uint8List(4 * 1024 * 1024 + 1),
    ]) {
      picker.selected = _MemoryFile(file);
      expect(
        (await transfer.importData('Import data')).status,
        DataTransferStatus.invalid,
      );
      expect((await database.loadFavorites()).single.name, 'existing');
      expect(
        (await projects.loadProjects()).single.draft.name,
        'Existing Project',
      );
    }
    picker.selected = _MemoryFile(_backup(2, [], projects: []));
    expect(await transfer.importData('Import data'), (
      status: DataTransferStatus.done,
      added: 0,
      skipped: 0,
    ));
  });
}

Uint8List _backup(
  int version,
  List<Map<String, String>> favorites, {
  List<Map<String, Object?>>? projects,
}) => utf8.encode(
  jsonEncode({
    'format': 'peekpub-data',
    'schemaVersion': version,
    'favorites': favorites,
    'projects': ?projects,
  }),
);

final class _MemoryFile extends PlatformFile {
  _MemoryFile(this.bytes);

  final Uint8List bytes;
  @override
  String get name => 'backup.json';
  @override
  Uri get uri => Uri.file('/tmp/backup.json');
  @override
  int lengthSync() => bytes.length;
  @override
  Future<int> length() async => bytes.length;
  @override
  Future<Uint8List> readAsBytes() async => bytes;
  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(bytes);
  @override
  Never get xFile => throw UnsupportedError('Test file');
}

class _Picker extends FilePickerPlatform {
  PlatformFile? selected;
  Uri? destination;
  Uint8List? exported;
  String? fileName;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => selected;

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
    this.fileName = fileName;
    exported = bytes;
    return destination;
  }
}
