import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

enum DataTransferStatus { done, downloadStarted, cancelled, invalid, failed }

typedef DataImportResult = ({
  DataTransferStatus status,
  int added,
  int skipped,
});

final class AppDataTransfer {
  AppDataTransfer(
    this._database,
    this._logger, {
    ProjectsRepository? projects,
    this._useBrowserDownloads = kIsWeb,
  }) : _projects = projects ?? ProjectsRepository(_database, _logger);

  static const _format = 'peekpub-data';
  static const _version = 2;
  static const _maximumSize = 4 * 1024 * 1024;
  final FavoritesDatabase _database;
  final ProjectsRepository _projects;
  final AppLogger _logger;
  final bool _useBrowserDownloads;

  Future<DataTransferStatus> exportData(String title) async {
    _logger.record(LogEvent.dataExport, LogOutcome.started);
    try {
      final favorites = await _database.loadFavorites();
      final projects = await _projects.loadProjects();
      final bytes = utf8.encode(
        jsonEncode({
          'format': _format,
          'schemaVersion': _version,
          'favorites': [
            for (final favorite in favorites)
              {
                'name': favorite.name,
                'savedVersion': favorite.savedVersion,
                'savedAt': favorite.savedAt.toUtc().toIso8601String(),
              },
          ],
          'projects': [for (final project in projects) project.draft.toJson()],
        }),
      );
      if (bytes.length > _maximumSize) {
        throw StateError('Backup exceeds the supported file size');
      }

      final destination = await FilePicker.saveFile(
        fileName: 'peekpub-data.json',
        bytes: bytes,
        mimeType: 'application/json',
        dialogTitle: title,
      );
      final status = _useBrowserDownloads
          ? DataTransferStatus.downloadStarted
          : destination == null
          ? DataTransferStatus.cancelled
          : DataTransferStatus.done;
      _logResult(LogEvent.dataExport, status);
      return status;
    } catch (_) {
      _logResult(LogEvent.dataExport, DataTransferStatus.failed);
      return DataTransferStatus.failed;
    }
  }

  Future<DataImportResult> importData(String title) async {
    _logger.record(LogEvent.dataImport, LogOutcome.started);
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: title,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (file == null) return _importResult(DataTransferStatus.cancelled);
      final reportedLength = file.lengthSync();
      if (reportedLength != null && reportedLength > _maximumSize) {
        return _importResult(DataTransferStatus.invalid);
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in file.readAsByteStream()) {
        if (chunk.length > _maximumSize - bytes.length) {
          return _importResult(DataTransferStatus.invalid);
        }
        bytes.add(chunk);
      }
      final backup = _parseBackup(utf8.decode(bytes.takeBytes()));
      final (
        favoritesAdded,
        projectsAdded,
      ) = await _database.transaction(() async {
        final favoritesAdded = await _database.mergeFavorites(backup.favorites);
        final projectsAdded = await _projects.mergeProjects(backup.projects);
        return (favoritesAdded, projectsAdded);
      });
      final total = backup.favorites.length + backup.projects.length;
      final added = favoritesAdded + projectsAdded;
      return _importResult(
        DataTransferStatus.done,
        added: added,
        skipped: total - added,
      );
    } on FormatException {
      return _importResult(DataTransferStatus.invalid);
    } catch (_) {
      return _importResult(DataTransferStatus.failed);
    }
  }

  ({List<SavedPackage> favorites, List<ProjectDraft> projects}) _parseBackup(
    String content,
  ) {
    final value = jsonDecode(content);
    if (value is! Map ||
        value['format'] != _format ||
        value['schemaVersion'] is! int ||
        (value['schemaVersion'] != 1 && value['schemaVersion'] != _version) ||
        value['favorites'] is! List ||
        (value['schemaVersion'] == _version && value['projects'] is! List)) {
      throw const FormatException('Unrecognized PeekPub backup');
    }
    final names = <String>{};
    final favorites = <SavedPackage>[];
    for (final entry in value['favorites'] as List) {
      if (entry is! Map) throw const FormatException('Invalid favorite entry');
      final name = entry['name'];
      final version = entry['savedVersion'];
      final timestamp = entry['savedAt'];
      final date = timestamp is String && timestamp.endsWith('Z')
          ? parsePackagePublication(timestamp)
          : null;
      if (name is! String ||
          !SavedPackage.isValidName(name) ||
          !names.add(name) ||
          version is! String ||
          parsePubVersion(version) == null ||
          date == null) {
        throw const FormatException('Invalid favorite entry');
      }
      favorites.add(SavedPackage(name: name, version: version, savedAt: date));
    }
    final rawProjects = value['schemaVersion'] == 1
        ? const <Object?>[]
        : value['projects'] as List;
    final projects = <ProjectDraft>[
      for (final entry in rawProjects) _parseProject(entry),
    ];
    return (favorites: favorites, projects: projects);
  }

  ProjectDraft _parseProject(Object? entry) {
    if (entry is! Map) throw const FormatException('Invalid project entry');
    try {
      final draft = ProjectDraft.fromJson(Map<String, dynamic>.from(entry));
      if (!draft.isValid) throw const FormatException('Invalid project entry');
      return draft;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid project entry');
    }
  }

  DataImportResult _importResult(
    DataTransferStatus status, {
    int added = 0,
    int skipped = 0,
  }) {
    _logResult(LogEvent.dataImport, status);
    return (status: status, added: added, skipped: skipped);
  }

  void _logResult(LogEvent event, DataTransferStatus status) {
    final (outcome, failure) = switch (status) {
      DataTransferStatus.done ||
      DataTransferStatus.downloadStarted => (LogOutcome.succeeded, null),
      DataTransferStatus.cancelled => (LogOutcome.cancelled, null),
      DataTransferStatus.invalid => (
        LogOutcome.failed,
        LogFailure.invalidInput,
      ),
      DataTransferStatus.failed => (LogOutcome.failed, LogFailure.storage),
    };
    _logger.record(event, outcome, failure: failure);
  }
}
