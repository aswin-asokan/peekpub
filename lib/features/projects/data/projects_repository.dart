import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';

typedef SavedProject = ({ProjectRow row, ProjectDraft draft});
typedef ProjectDestination = ({int id, String member});

class ProjectsRepository {
  ProjectsRepository(this.database, this._logger);

  final FavoritesDatabase database;
  final AppLogger _logger;

  Stream<List<SavedProject>> watchProjects() =>
      (database.select(database.projects)
            ..orderBy([(row) => OrderingTerm.desc(row.id)]))
          .watch()
          .map((rows) => rows.map(_decode).toList());

  Future<List<SavedProject>> loadProjects() async =>
      (await database.select(database.projects).get()).map(_decode).toList();

  Stream<List<ProjectPackage>> watchPackages() =>
      database.select(database.projectPackages).watch();

  Stream<List<ProjectSdkFeed>> watchSdkFeeds() =>
      database.select(database.projectSdkFeeds).watch();

  Stream<bool> watchNotifications() => database
      .select(database.updateSettings)
      .watchSingle()
      .map((row) => row.projectNotificationsEnabled);

  Future<void> setNotifications(bool enabled) async {
    await database
        .update(database.updateSettings)
        .write(
          UpdateSettingsCompanion(projectNotificationsEnabled: Value(enabled)),
        );
  }

  Future<int> save(ProjectDraft draft, {ProjectRow? previous}) =>
      _logged(LogEvent.projectSave, () async {
        if (!draft.isValid) throw const FormatException('Invalid project');
        final snapshot = jsonEncode(draft.toJson());
        final id = previous == null
            ? await database
                  .into(database.projects)
                  .insert(ProjectsCompanion.insert(snapshot: snapshot))
            : await _replace(previous, snapshot);
        await _syncPackages();
        return id;
      });

  Future<void> remove(int id) => _logged(LogEvent.projectRemove, () async {
    await (database.delete(
      database.projects,
    )..where((row) => row.id.equals(id))).go();
    await _syncPackages();
  });

  Future<int> mergeProjects(List<ProjectDraft> drafts) =>
      database.transaction(() async {
        final existing = (await loadProjects())
            .map((project) => jsonEncode(project.draft.toJson()))
            .toSet();
        var added = 0;
        for (final draft in drafts) {
          if (!draft.isValid) throw const FormatException('Invalid project');
          final snapshot = jsonEncode(draft.toJson());
          if (!existing.add(snapshot)) continue;
          await database
              .into(database.projects)
              .insert(ProjectsCompanion.insert(snapshot: snapshot));
          added++;
        }
        if (added > 0) await _syncPackages();
        return added;
      });

  Future<void> markPackageUpdated(
    ProjectRow project, {
    required String memberName,
    required String packageName,
    required bool dev,
    required String latest,
  }) => _logged(LogEvent.projectMarkUpdated, () async {
    final draft = _decode(project).draft;
    final member = draft.members.singleWhere(
      (entry) => entry.name == memberName,
    );
    final dependency = member.dependencies.firstWhere(
      (entry) =>
          entry.name == packageName &&
          entry.dev == dev &&
          entry.source == DependencySource.pub,
    );
    if (!dependency.canMarkUpdated(latest)) return;
    dependency.version = latest;
    await _replace(project, jsonEncode(draft.toJson()));
  });

  Future<void> addToProjects(
    String package,
    List<ProjectDestination> destinations, {
    String version = '',
  }) => _logged(LogEvent.projectSave, () async {
    if (!SavedPackage.isValidName(package)) throw const FormatException();
    for (final destination in destinations) {
      final row = await (database.select(
        database.projects,
      )..where((row) => row.id.equals(destination.id))).getSingle();
      final draft = _decode(row).draft;
      final member = draft.members
          .where((entry) => entry.name == destination.member)
          .single;
      if (member.dependencies.any((entry) => entry.name == package)) continue;
      member.dependencies.add(
        ProjectDependency(name: package, version: version, manual: true),
      );
      await _replace(row, jsonEncode(draft.toJson()));
    }
    await _syncPackages();
  });

  Future<int> _replace(ProjectRow previous, String snapshot) async {
    final changed =
        await (database.update(database.projects)..where(
              (row) =>
                  row.id.equals(previous.id) &
                  row.revision.equals(previous.revision),
            ))
            .write(
              ProjectsCompanion(
                snapshot: Value(snapshot),
                revision: Value(previous.revision + 1),
              ),
            );
    if (changed != 1) throw StateError('Project changed');
    return previous.id;
  }

  Future<void> _syncPackages() async {
    final names = {
      for (final project in await loadProjects())
        ...project.draft.publicPackages,
    };
    final table = database.projectPackages;
    final existing = await database.select(table).get();
    final existingNames = existing.map((row) => row.name).toSet();
    final removed = existingNames.difference(names);
    if (removed.isNotEmpty) {
      await (database.delete(
        table,
      )..where((row) => row.name.isIn(removed))).go();
    }
    await database.batch((batch) {
      batch.insertAll(table, [
        for (final name in names.difference(existingNames))
          ProjectPackagesCompanion.insert(name: name),
      ]);
    });
  }

  Future<T> _logged<T>(LogEvent event, Future<T> Function() action) async {
    _logger.record(event, LogOutcome.started);
    try {
      final result = await database.transaction(action);
      _logger.record(event, LogOutcome.succeeded);
      return result;
    } catch (_) {
      _logger.record(event, LogOutcome.failed, failure: LogFailure.storage);
      rethrow;
    }
  }

  SavedProject _decode(ProjectRow row) => (
    row: row,
    draft: ProjectDraft.fromJson(
      jsonDecode(row.snapshot) as Map<String, dynamic>,
    ),
  );
}
