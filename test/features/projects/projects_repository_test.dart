import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/projects/data/project_checker.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/data/pubspec_import.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';

import '../favorites/fake_log_store.dart';

void main() {
  late FavoritesDatabase database;
  late AppLogger logger;
  late ProjectsRepository repository;

  setUp(() {
    database = FavoritesDatabase(NativeDatabase.memory());
    logger = AppLogger(FakeLogStore());
    repository = ProjectsRepository(database, logger);
  });

  tearDown(() async {
    await database.close();
    await logger.flush();
  });

  test('partial imports retain workspace resolution and one project ID', () async {
    const client =
        'name: app\nresolution: workspace\ndependencies:\n  core: any\n  local: any\n  http: ^1.0.0';
    final initial = parsePubspecs([
      (
        'root',
        'name: repo\nworkspace: [app, core]\ndependency_overrides:\n  local: {path: ../local}',
      ),
      ('app', client),
      ('core', 'name: core\nresolution: workspace'),
    ]);
    final id = await repository.save(initial);
    final saved = (await repository.loadProjects()).single;
    final update = parsePubspecs(
      [
        ('app', '$client\nversion: 1.2.3'),
        ('web', 'name: web_app\ndependencies:\n  http: ^2.0.0'),
      ],
      previous: saved.draft,
      isMonorepo: true,
    );
    final merged = saved.draft.mergeReimport(update).draft;
    expect(await repository.save(merged, previous: saved.row), id);
    final draft = (await repository.loadProjects()).single.draft;
    expect(draft.members.map((m) => m.name), [
      'repo',
      'app',
      'core',
      'web_app',
    ]);
    expect(draft.members[1].version, '1.2.3');
    expect(draft.members[1].dependencies.map((d) => d.source), [
      DependencySource.workspace,
      DependencySource.overridden,
      DependencySource.pub,
    ]);
    expect(draft.publicPackages, {'http'});
    expect(draft.members[1].dependencies.last.version, '^1.0.0');
    expect(draft.members.last.dependencies.single.version, '^2.0.0');
  });

  test('loads previously saved version fields as one editable value', () {
    final member = ProjectMember.fromJson({
      'name': 'client',
      'version': '',
      'usesFlutter': true,
      'dartVersion': '',
      'dartRequirement': '^3.6.0',
      'flutterVersion': '3.29.0',
      'flutterRequirement': '>=3.22.0',
      'dependencies': [
        {
          'name': 'http',
          'source': 'pub',
          'constraint': '^1.0.0',
          'current': '1.3.0',
          'dev': false,
          'manual': false,
        },
      ],
    });

    expect(member.dartVersion, '^3.6.0');
    expect(member.flutterVersion, '3.29.0');
    expect(member.dependencies.single.version, '1.3.0');
    member.dartVersion = '';
    member.dependencies.single.version = '';
    final restored = ProjectMember.fromJson(member.toJson());
    expect(restored.dartVersion, isEmpty);
    expect(restored.dependencies.single.version, isEmpty);
  });

  test(
    'upgrades version one storage and preserves Favorites settings',
    () async {
      final legacy = FavoritesDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
        CREATE TABLE favorites (
          id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE,
          saved_version TEXT NOT NULL, saved_at INTEGER NOT NULL,
          latest_version TEXT, notified_version TEXT, last_checked_at INTEGER,
          next_check_at INTEGER, failures INTEGER NOT NULL DEFAULT 0
        );
        INSERT INTO favorites (name, saved_version, saved_at)
          VALUES ('http', '1.0.0', 0);
        CREATE TABLE update_settings (
          id INTEGER PRIMARY KEY NOT NULL, notifications_enabled INTEGER NOT NULL DEFAULT 0,
          lease_until INTEGER NOT NULL DEFAULT 0, throttled_until INTEGER
        );
        INSERT INTO update_settings (id, notifications_enabled) VALUES (1, 1);
        PRAGMA user_version = 1;
      ''');
          },
        ),
      );
      addTearDown(legacy.close);
      final upgraded = ProjectsRepository(legacy, logger);
      expect((await legacy.loadFavorites()).single.savedVersion, '1.0.0');
      expect(await legacy.notificationsEnabled(), isTrue);
      expect(await upgraded.watchNotifications().first, isFalse);
      await upgraded.save(ProjectDraft(name: 'After migration'));
      expect(
        (await upgraded.loadProjects()).single.draft.name,
        'After migration',
      );
    },
  );

  test(
    'upgrades version two project releases without inventing check dates',
    () async {
      final legacy = FavoritesDatabase(
        NativeDatabase.memory(
          setup: (sqlite) {
            sqlite.execute('''
            CREATE TABLE favorites (
              id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE,
              saved_version TEXT NOT NULL, saved_at INTEGER NOT NULL,
              latest_version TEXT, notified_version TEXT, last_checked_at INTEGER,
              next_check_at INTEGER, failures INTEGER NOT NULL DEFAULT 0
            );
            INSERT INTO favorites (name, saved_version, saved_at, latest_version, next_check_at, failures)
              VALUES ('http', '1.0.0', 0, '2.0.0', 100, 0),
                     ('retry', '1.0.0', 0, NULL, 200, 1);
            CREATE TABLE project_packages (
              id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE,
              latest TEXT, published_at INTEGER, discontinued INTEGER,
              checked INTEGER NOT NULL DEFAULT 0,
              pending INTEGER NOT NULL DEFAULT 0,
              unavailable INTEGER NOT NULL DEFAULT 0, next_check_at INTEGER
            );
            INSERT INTO project_packages (name, latest, checked)
              VALUES ('http', '1.0.0', 1);
            PRAGMA user_version = 2;
          ''');
          },
        ),
      );
      addTearDown(legacy.close);
      final releases = await ProjectsRepository(
        legacy,
        logger,
      ).watchPackages().first;
      expect(releases.single.latest, '1.0.0');
      expect(releases.single.lastCheckedAt, isNull);
      final favorites = await legacy.loadFavorites();
      expect(favorites.first.latestVersion, '2.0.0');
      expect(favorites.first.publishedAt, isNull);
      expect(favorites.first.discontinued, isNull);
      expect(favorites.first.nextCheckAt, isNull);
      expect(favorites.last.nextCheckAt?.millisecondsSinceEpoch, 200000);
    },
  );

  test('preserves declarations and identifies private and local sources', () {
    final draft = parsePubspecs([
      (
        'root',
        '''
name: work
workspace:
  - apps/client
  - modules/shared
environment:
  sdk: ^3.6.0
''',
      ),
      (
        'client',
        '''
name: client
resolution: workspace
environment:
  sdk: ^3.7.0
  flutter: '>=3.29.0'
dependencies:
  shared: ^1.0.0
  http: 1.3.0
  private_package:
    hosted: https://private.invalid
    version: ^1.0.0
dev_dependencies:
  internal: any
dependency_overrides:
  internal:
    path: ../internal
''',
      ),
      (
        'shared',
        '''
name: shared
resolution: workspace
''',
      ),
    ]);
    expect(draft.name, 'work');
    final client = draft.members[1];
    expect(client.isFlutter, isTrue);
    expect(client.dartVersion, '^3.7.0');
    expect(client.dependencies.map((entry) => entry.source), [
      DependencySource.workspace,
      DependencySource.pub,
      DependencySource.hosted,
      DependencySource.path,
    ]);
    expect(client.dependencies[1].version, '1.3.0');
    expect(client.dependencies.last.dev, isTrue);
    expect(draft.publicPackages, {'http'});
    expect(
      () => parsePubspecs([
        ('duplicate', 'name: same'),
        ('duplicate', 'name: same'),
      ]),
      throwsA(isA<PubspecImportException>()),
    );
  });

  test('a rootless workspace queues only public dependencies', () async {
    final draft = parsePubspecs(const [
      (
        'client',
        '''
name: client
resolution: workspace
environment:
  sdk: ^3.6.0
dependencies:
  internal_sibling: ^1.0.0
  internal_override: any
  http: ^1.0.0
''',
      ),
      (
        'sibling',
        '''
name: internal_sibling
version: 1.0.0
resolution: workspace
environment:
  sdk: ^3.6.0
dependency_overrides:
  internal_override:
    path: ../internal_override
''',
      ),
    ])..name = 'Partial workspace';
    expect(draft.members.first.dependencies.map((entry) => entry.source), [
      DependencySource.workspace,
      DependencySource.overridden,
      DependencySource.pub,
    ]);
    await repository.save(draft);
    final queued = await database.select(database.projectPackages).get();
    expect(queued.map((entry) => entry.name), ['http']);
  });

  test(
    'forced project checks report a busy lease and server backoff',
    () async {
      await repository.save(
        ProjectDraft(
          name: 'Refresh project',
          members: [
            ProjectMember(dependencies: [ProjectDependency(name: 'http')]),
          ],
        ),
      );
      final now = DateTime.now();
      final requests = <String>[];
      final retryAt = now.add(const Duration(minutes: 15));
      final projects = ProjectChecker(database, (name) async {
        requests.add(name);
        return (
          release: (
            status: PackageReleaseStatus.retry,
            version: null,
            retryAt: retryAt,
          ),
          discontinued: null,
          publishedAt: null,
        );
      }, logger);
      final checker = FavoriteUpdateChecker(
        database: database,
        readRelease: (_) async =>
            throw StateError('Expected a project-only check'),
        checkProjects: projects.checkWithinClaim,
        logger: logger,
      );
      Future<FavoriteCheckOutcome> refresh() =>
          checker.check(force: true, projectsOnly: true);

      final claim = await database.claimCheck(now, const Duration(minutes: 1));
      expect(await refresh(), FavoriteCheckOutcome.busy);
      expect(requests, isEmpty);
      await database.releaseCheck(claim!);
      expect(await refresh(), FavoriteCheckOutcome.partial);
      expect(requests, ['http']);
      expect(await refresh(), FavoriteCheckOutcome.partial);
      expect(requests, ['http']);
    },
  );

  test(
    'adds to selected members atomically and preserves existing version',
    () async {
      final first = await repository.save(
        ProjectDraft(
          name: 'One',
          members: [
            ProjectMember(name: 'primary'),
            ProjectMember(
              name: 'secondary',
              dependencies: [
                ProjectDependency(name: 'http', manual: true, version: '1.0.0'),
              ],
            ),
          ],
        ),
      );
      final second = await repository.save(ProjectDraft(name: 'Two'));
      final entries = [
        (id: first, member: 'secondary'),
        (id: second, member: ''),
      ];
      await repository.addToProjects('http', entries);
      await repository.addToProjects('http', entries);
      final saved = await repository.loadProjects();
      expect(saved[0].draft.members.first.dependencies, isEmpty);
      expect(saved[0].draft.members.last.dependencies.single.version, '1.0.0');
      expect(
        saved[1].draft.members.single.dependencies.single.version,
        isEmpty,
      );
      expect(await repository.watchPackages().first, hasLength(1));

      await expectLater(
        repository.addToProjects('yaml', [
          (id: first, member: 'primary'),
          (id: second, member: 'missing'),
        ]),
        throwsStateError,
      );
      expect(
        (await repository.loadProjects())
            .first
            .draft
            .members
            .first
            .dependencies,
        isEmpty,
      );
    },
  );

  test(
    'keeps replaced members and packages safe from in-flight results',
    () async {
      final first = await repository.save(ProjectDraft(name: 'Previous'));
      await repository.addToProjects('http', [(id: first, member: '')]);
      final started = Completer<void>();
      final response = Completer<PackageReleaseMetadata>();
      final checker = ProjectChecker(database, (_) {
        started.complete();
        return response.future;
      }, logger);
      final now = DateTime.now();
      final claim = (await database.claimCheck(
        now,
        const Duration(minutes: 2),
      ))!;
      final pending = checker.checkWithinClaim(
        claim,
        deadline: now.add(const Duration(seconds: 10)),
      );
      await started.future;
      await repository.remove(first);
      final second = await repository.save(ProjectDraft(name: 'Replacement'));
      await repository.addToProjects('http', [(id: second, member: '')]);
      response.complete(_release('1.0.0', false));
      await pending;
      expect((await repository.watchPackages().first).single.latest, isNull);
    },
  );

  test(
    'baselines silently, retries delivery, and deduplicates a shared package',
    () async {
      final first = await repository.save(ProjectDraft(name: 'One'));
      final second = await repository.save(ProjectDraft(name: 'Two'));
      await repository.addToProjects('http', [
        (id: first, member: ''),
        (id: second, member: ''),
      ]);
      await repository.setNotifications(true);
      var result = _release('1.0.0', false);
      var requests = 0;
      var deliver = false;
      final summaries = <int>[];
      final checker = ProjectChecker(
        database,
        (_) async {
          requests++;
          return result;
        },
        logger,
        sendSummary: (count) async {
          summaries.add(count);
          return deliver;
        },
      );
      final now = DateTime.now();
      final claim = (await database.claimCheck(
        now,
        const Duration(minutes: 2),
      ))!;
      Future<void> check() => checker.checkWithinClaim(
        claim,
        deadline: now.add(const Duration(minutes: 1)),
        force: true,
      );
      await check();
      expect(summaries, isEmpty);
      result = _release('1.1.0', true);
      await check();
      expect(summaries, [1]);
      expect((await repository.watchPackages().first).single.pending, isTrue);
      deliver = true;
      await check();
      await check();
      expect(summaries, [1, 1]);
      expect(requests, 4);
    },
  );
}

PackageReleaseMetadata _release(String version, bool discontinued) => (
  release: (
    status: PackageReleaseStatus.found,
    version: version,
    retryAt: null,
  ),
  publishedAt: DateTime.utc(2026, 12),
  discontinued: discontinued,
);
