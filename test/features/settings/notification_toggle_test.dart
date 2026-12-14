import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_notifications_option.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/favorite_notifications_option.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

import '../favorites/fake_log_store.dart';
import '../platform_variants.dart';

enum _Scenario { grant, deny, error, disable, writeFailure, dispose }

void main() {
  testWidgets('Notification settings opens both options and supports back', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final logger = AppLogger(FakeLogStore());
    final db = _Database(_Scenario.grant);
    addTearDown(db.close);
    final cubit = FavoritesCubit(
      db,
      FavoriteUpdateChecker(
        database: db,
        logger: logger,
        readRelease: (_) async => throw StateError('unexpected network'),
      ),
      logger,
    );
    addTearDown(cubit.close);
    await cubit.reload();
    final router = createAppRouter(initialLocation: '/settings');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: logger),
          RepositoryProvider.value(value: FavoriteNotifications()),
          RepositoryProvider<ProjectsRepository>.value(
            value: _Projects(db, logger),
          ),
        ],
        child: BlocProvider.value(
          value: cubit,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNothing);
    await tester.tap(find.text('Notification settings'));
    await tester.pumpAndSettle();
    expect(find.text('Project notifications'), findsOneWidget);
    expect(find.text('Favorite update notifications'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(2));
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      await tester.binding.handlePopRoute();
    } else {
      expect(find.textContaining('even when minimized'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    }
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Notification settings'), findsOneWidget);
  }, variant: mobileAndDesktop);

  for (final project in [false, true]) {
    final event = project
        ? LogEvent.projectNotifications
        : LogEvent.favoriteNotifications;
    for (final scenario in _Scenario.values) {
      testWidgets('${event.label} ${scenario.name}', (tester) async {
        final logger = AppLogger(FakeLogStore());
        final db = _Database(scenario);
        addTearDown(db.close);
        final repo = _Projects(db, logger);
        final cubit = FavoritesCubit(
          db,
          FavoriteUpdateChecker(
            database: db,
            logger: logger,
            readRelease: (_) async => throw StateError('unexpected network'),
          ),
          logger,
        );
        addTearDown(cubit.close);
        await cubit.reload();
        final permission = Completer<bool>();
        var requests = 0;
        Future<bool> request() {
          requests++;
          return permission.future;
        }

        await tester.pumpWidget(
          RepositoryProvider.value(
            value: logger,
            child: RepositoryProvider<ProjectsRepository>.value(
              value: repo,
              child: BlocProvider.value(
                value: cubit,
                child: MaterialApp(
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: Scaffold(
                    body: project
                        ? ProjectNotificationsOption(requestPermission: request)
                        : FavoriteNotificationsOption(
                            requestPermission: request,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final toggle = find.byType(Switch);
        final change = tester.widget<Switch>(toggle).onChanged!;
        final enable = scenario != _Scenario.disable;
        change(enable);
        change(enable);
        await tester.pump();
        if (enable) {
          expect(tester.widget<Switch>(toggle).onChanged, isNull);
          if (scenario == _Scenario.dispose) {
            await tester.pumpWidget(const SizedBox.shrink());
          }
          if (scenario == _Scenario.error) {
            permission.completeError(StateError('private'));
          } else {
            permission.complete(scenario != _Scenario.deny);
          }
        }
        await tester.pumpAndSettle();
        final cancelled = scenario == _Scenario.dispose && !project;
        final denied = scenario == _Scenario.deny;
        final wrote = !cancelled && !denied && scenario != _Scenario.error;
        expect(requests, enable ? 1 : 0);
        expect(db.writes, wrote ? [enable] : isEmpty);
        final loc = lookupAppLocalizations(const Locale('en'));
        final failed =
            denied ||
            scenario == _Scenario.error ||
            scenario == _Scenario.writeFailure;
        if (failed) {
          expect(
            find.text(switch (scenario) {
              _Scenario.deny => loc.favoriteNotificationDenied,
              _Scenario.error => loc.notificationsUnavailable,
              _ => loc.favoriteNotificationFailed,
            }),
            findsOneWidget,
          );
        }
        final log = await logger.snapshot();
        expect(event.label.allMatches(log), hasLength(cancelled ? 0 : 1));
        if (!cancelled) {
          expect(
            log,
            contains('${event.label}: ${failed ? 'failed' : 'succeeded'}'),
          );
        }
        expect(log, isNot(contains('private')));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}

class _Database extends FavoritesDatabase {
  _Database(this.scenario) : super(NativeDatabase.memory());
  final _Scenario scenario;
  final writes = <bool>[];
  @override
  Future<List<Favorite>> loadFavorites() async => [];
  @override
  Future<bool> notificationsEnabled() async => scenario == _Scenario.disable;
  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    writes.add(enabled);
    if (scenario == _Scenario.writeFailure) throw StateError('private');
  }
}

class _Projects extends ProjectsRepository {
  _Projects(this.db, AppLogger logger) : super(db, logger);
  final _Database db;
  @override
  Stream<bool> watchNotifications() =>
      Stream.fromFuture(db.notificationsEnabled());
  @override
  Future<void> setNotifications(bool enabled) =>
      db.setNotificationsEnabled(enabled);
}
