import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';

import 'fake_log_store.dart';

const _latest = (
  status: PackageReleaseStatus.found,
  version: '1.0.0+2',
  retryAt: null,
);

void main() {
  late AppLogger logger;
  late DateTime now;

  setUp(() {
    logger = AppLogger(FakeLogStore());
    now = DateTime.utc(2026, 12, 7);
  });

  test('a resumed worker cannot overwrite the check that replaced its expired claim', () async {
    final database = FavoritesDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.addFavorite(_saved('example', now));
    final requested = Completer<void>();
    final release = Completer<PackageReleaseResult>();
    final old = FavoriteUpdateChecker(
      database: database,
      readRelease: (_) {
        requested.complete();
        return release.future.then(_metadata);
      },
      logger: logger,
      now: () => now,
    ).check();
    await requested.future;

    now = now.add(const Duration(minutes: 3));
    final fresh = FavoriteUpdateChecker(
      database: database,
      readRelease: (_) async => _metadata(_latest),
      logger: logger,
      now: () => now,
    );
    expect(await fresh.check(), FavoriteCheckOutcome.complete);
    release.complete((
      status: PackageReleaseStatus.found,
      version: '1.0.0',
      retryAt: null,
    ));
    await old;
    expect(
      (await database.loadFavorites()).single.latestVersion,
      _latest.version,
    );
  });

  test(
    'saved version and delivered release survive reopening the database',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'peekpub-favorites-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/favorites.sqlite');
      var database = FavoritesDatabase(NativeDatabase(file));
      final notifications = <int>[];
      FavoriteUpdateChecker checker() => FavoriteUpdateChecker(
        database: database,
        readRelease: (_) async => _metadata(_latest),
        sendSummary: (count) async {
          notifications.add(count);
          return true;
        },
        logger: logger,
        now: () => now,
      );
      await database.addFavorite(_saved('example', now));
      await database.setNotificationsEnabled(true);
      expect(await checker().check(), FavoriteCheckOutcome.complete);
      expect(notifications, [1]);
      await database.close();

      database = FavoritesDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final saved = (await database.loadFavorites()).single;
      expect(saved.savedVersion, '1.0.0+1');
      expect(saved.savedAt.toUtc(), now);
      expect(saved.latestVersion, '1.0.0+2');
      expect(saved.notifiedVersion, '1.0.0+2');
      expect(await checker().check(force: true), FavoriteCheckOutcome.complete);
      expect(notifications, [1]);
    },
  );

  test(
    'overlapping checks and an old result cannot change a re-added favorite',
    () async {
      final database = FavoritesDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final requested = Completer<void>();
      final release = Completer<PackageReleaseResult>();
      final checker = FavoriteUpdateChecker(
        database: database,
        readRelease: (_) {
          requested.complete();
          return release.future.then(_metadata);
        },
        logger: logger,
        now: () => now,
      );

      await database.addFavorite(_saved('example', now));
      final original = (await database.loadFavorites()).single;
      final check = checker.check();
      await requested.future;
      expect(await checker.check(force: true), FavoriteCheckOutcome.busy);
      await database.removeFavorite(original.id);
      await database.addFavorite(_saved('example', now));
      release.complete(_latest);
      expect(await check, FavoriteCheckOutcome.complete);

      final readded = (await database.loadFavorites()).single;
      expect(readded.id, isNot(original.id));
      expect(readded.latestVersion, isNull);
      expect(readded.lastCheckedAt, isNull);
    },
  );

  test(
    'schedules retry and keeps the last release through a transient failure',
    () async {
      final database = FavoritesDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await database.addFavorite(_saved('example', now));
      var reads = 0;
      final publication = DateTime.utc(2024);
      PackageReleaseResult release = _latest;
      final checker = FavoriteUpdateChecker(
        database: database,
        readRelease: (_) async {
          reads++;
          return release.status == PackageReleaseStatus.found
              ? (release: release, publishedAt: publication, discontinued: true)
              : _metadata(release);
        },
        logger: logger,
        now: () => now,
      );
      await checker.check();
      expect(reads, 1);
      final retryAt = now.add(const Duration(minutes: 45));
      release = (
        status: PackageReleaseStatus.retry,
        version: null,
        retryAt: retryAt,
      );
      expect(await checker.check(force: true), FavoriteCheckOutcome.partial);
      expect(reads, 2);
      expect(
        (await database.loadFavorites()).single.latestVersion,
        _latest.version,
      );
      final cached = (await database.loadFavorites()).single;
      expect(cached.publishedAt?.toUtc(), publication);
      expect(cached.discontinued, isTrue);

      now = now.add(const Duration(minutes: 44));
      expect(await checker.check(force: true), FavoriteCheckOutcome.partial);
      expect(reads, 2);

      now = retryAt;
      release = (
        status: PackageReleaseStatus.found,
        version: '1.0.0',
        retryAt: null,
      );
      expect(await checker.check(), FavoriteCheckOutcome.complete);
      expect(reads, 3);
      expect((await database.loadFavorites()).single.latestVersion, '1.0.0');
    },
  );

  test(
    'denied delivery can retry and records only a successful submission',
    () async {
      final database = FavoritesDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await database.addFavorite(_saved('example', now));
      await database.setNotificationsEnabled(true);
      var permitted = false;
      var deliveries = 0;
      final checker = FavoriteUpdateChecker(
        database: database,
        readRelease: (_) async => _metadata(_latest),
        sendSummary: (count) async {
          expect(count, 1);
          deliveries++;
          return permitted;
        },
        logger: logger,
        now: () => now,
      );
      await checker.check();
      final saved = (await database.loadFavorites()).single;
      expect(saved.latestVersion, _latest.version);
      expect(saved.notifiedVersion, isNull);
      expect(deliveries, 1);

      permitted = true;
      await checker.check();
      await checker.check(force: true);
      expect(deliveries, 2);
      expect(
        (await database.loadFavorites()).single.notifiedVersion,
        _latest.version,
      );
    },
  );
}

SavedPackage _saved(String name, DateTime now) =>
    SavedPackage(name: name, version: '1.0.0+1', savedAt: now);

PackageReleaseMetadata _metadata(PackageReleaseResult release) =>
    (release: release, publishedAt: null, discontinued: null);
