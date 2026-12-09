import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/data/project_tables.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

part 'favorites_database.g.dart';

const favoriteReleaseCheckInterval = Duration(days: 1);

class Favorites extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get savedVersion => text()();
  DateTimeColumn get savedAt => dateTime()();
  TextColumn get latestVersion => text().nullable()();
  DateTimeColumn get publishedAt => dateTime().nullable()();
  BoolColumn get discontinued => boolean().nullable()();
  TextColumn get notifiedVersion => text().nullable()();
  DateTimeColumn get lastCheckedAt => dateTime().nullable()();
  DateTimeColumn get nextCheckAt => dateTime().nullable()();
  IntColumn get failures => integer().withDefault(const Constant(0))();
}

@DataClassName('UpdateSettingsData')
class UpdateSettings extends Table {
  IntColumn get id => integer()();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get projectNotificationsEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get leaseUntil => integer().withDefault(const Constant(0))();
  DateTimeColumn get throttledUntil => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Favorites,
    UpdateSettings,
    Projects,
    ProjectPackages,
    ProjectSdkFeeds,
  ],
)
class FavoritesDatabase extends _$FavoritesDatabase {
  FavoritesDatabase(super.e);

  FavoritesDatabase.open()
    : super(
        driftDatabase(
          name: 'peekpub_favorites',
          native: DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
            setup: (database) {
              database.execute('PRAGMA busy_timeout = 5000');
              database.execute('PRAGMA journal_mode = WAL');
            },
          ),
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
            onResult: (result) {
              if (result.chosenImplementation ==
                  WasmStorageImplementation.inMemory) {
                unawaited(result.resolvedExecutor.close());
                throw StateError('Persistent browser storage is unavailable');
              }
            },
          ),
        ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await into(updateSettings)
          .insert(const UpdateSettingsCompanion(id: Value(1)));
    },
    onUpgrade: (migrator, from, to) async {
      await transaction(() async {
        if (from < 2) {
          await migrator.addColumn(
            updateSettings,
            updateSettings.projectNotificationsEnabled,
          );
          await migrator.createTable(projects);
          await migrator.createTable(projectPackages);
          await migrator.createTable(projectSdkFeeds);
        } else if (from < 3) {
          await migrator.addColumn(
            projectPackages,
            projectPackages.lastCheckedAt,
          );
        }
        if (from < 4) {
          await migrator.addColumn(favorites, favorites.publishedAt);
          await migrator.addColumn(favorites, favorites.discontinued);
          // Refresh older release snapshots while keeping scheduled retries.
          await (update(favorites)..where((row) => row.failures.equals(0)))
              .write(const FavoritesCompanion(nextCheckAt: Value(null)));
        }
      });
    },
  );

  Future<List<Favorite>> loadFavorites() =>
      (select(favorites)..orderBy([(row) => OrderingTerm.asc(row.name)])).get();

  Future<void> addFavorite(
    SavedPackage package, {
    StableReleaseSnapshot? stableRelease,
  }) async {
    final entry = _entry(package);
    await into(favorites).insert(switch (stableRelease) {
      (
        :final version,
        :final checkedAt,
        :final publishedAt,
        :final discontinued,
      ) =>
        entry.copyWith(
          latestVersion: Value(version),
          publishedAt: Value(publishedAt),
          discontinued: Value(discontinued),
          lastCheckedAt: Value(checkedAt),
          nextCheckAt: Value(checkedAt.add(favoriteReleaseCheckInterval)),
        ),
      null => entry,
    }, mode: InsertMode.insertOrIgnore);
  }

  Future<void> removeFavorite(int id) async {
    await (delete(favorites)..where((row) => row.id.equals(id))).go();
  }

  Future<void> markFavoriteUpdated(Favorite favorite) async {
    final latest = favorite.latestVersion;
    if (!isNewerPubVersion(latest, favorite.savedVersion)) return;
    await (update(favorites)..where(
          (row) =>
              row.id.equals(favorite.id) &
              row.savedVersion.equals(favorite.savedVersion),
        ))
        .write(FavoritesCompanion(savedVersion: Value(latest!)));
  }

  Future<int> mergeFavorites(List<SavedPackage> packages) =>
      transaction(() async {
        var added = 0;
        for (final package in packages) {
          final inserted = await into(favorites).insertReturningOrNull(
            _entry(package),
            mode: InsertMode.insertOrIgnore,
          );
          if (inserted != null) added++;
        }
        return added;
      });

  FavoritesCompanion _entry(SavedPackage package) => FavoritesCompanion.insert(
    name: package.name,
    savedVersion: package.version,
    savedAt: package.savedAt.toUtc(),
  );

  Future<bool> notificationsEnabled() async => (await (select(
    updateSettings,
  )..where((row) => row.id.equals(1))).getSingle()).notificationsEnabled;

  Future<void> setNotificationsEnabled(bool enabled) async {
    await (update(updateSettings)..where((row) => row.id.equals(1))).write(
      UpdateSettingsCompanion(notificationsEnabled: Value(enabled)),
    );
  }

  Future<DateTime?> throttledUntil() async =>
      (await select(updateSettings).getSingle()).throttledUntil;

  Future<void> deferRequestsUntil(DateTime until, int claim) async {
    await (update(updateSettings)
          ..where((row) => row.id.equals(1) & row.leaseUntil.equals(claim)))
        .write(UpdateSettingsCompanion(throttledUntil: Value(until)));
  }

  Future<int?> claimCheck(DateTime now, Duration lease) async {
    final start = now.millisecondsSinceEpoch;
    final end = start + lease.inMilliseconds;
    final claimed =
        await (update(updateSettings)..where(
              (row) =>
                  row.id.equals(1) &
                  row.leaseUntil.isSmallerOrEqualValue(start),
            ))
            .write(UpdateSettingsCompanion(leaseUntil: Value(end)));
    return claimed == 1 ? end : null;
  }

  Future<void> releaseCheck(int claim) async {
    await (update(updateSettings)
          ..where((row) => row.id.equals(1) & row.leaseUntil.equals(claim)))
        .write(const UpdateSettingsCompanion(leaseUntil: Value(0)));
  }

  Future<List<Favorite>> dueFavorites(DateTime now, {required bool force}) {
    final query = select(favorites)
      ..orderBy([
        (row) => OrderingTerm.asc(row.nextCheckAt),
        (row) => OrderingTerm.asc(row.id),
      ]);
    if (!force) {
      query.where(
        (row) =>
            row.nextCheckAt.isNull() |
            row.nextCheckAt.isSmallerOrEqualValue(now),
      );
    }
    return query.get();
  }

  Future<bool> canSendNotifications(int claim) async =>
      (await (select(updateSettings)..where(
            (row) =>
                row.id.equals(1) &
                row.leaseUntil.equals(claim) &
                row.notificationsEnabled,
          ))
          .getSingleOrNull()) !=
      null;

  Future<void> updateCheckResult(
    int id,
    FavoritesCompanion result,
    int claim,
  ) async {
    final activeClaim = select(updateSettings)
      ..where((row) => row.id.equals(1) & row.leaseUntil.equals(claim));
    await (update(favorites)
          ..where((row) => row.id.equals(id) & existsQuery(activeClaim)))
        .write(result);
  }

  Future<void> recordNotifications(List<Favorite> delivered, int claim) =>
      transaction(() async {
        for (final favorite in delivered) {
          await updateCheckResult(
            favorite.id,
            FavoritesCompanion(notifiedVersion: Value(favorite.latestVersion)),
            claim,
          );
        }
      });
}
