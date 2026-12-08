import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';

import 'fake_log_store.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'Favorites and data settings fit ${locale.languageCode} in ${theme.name} mode',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 640));
          addTearDown(() => tester.binding.setSurfaceSize(null));

          final database = FavoritesDatabase(NativeDatabase.memory());
          addTearDown(database.close);
          final logger = AppLogger(FakeLogStore());
          final favorites = FavoritesCubit(
            database,
            FavoriteUpdateChecker(
              database: database,
              readRelease: (_) async => (
                status: PackageReleaseStatus.found,
                version: '10.0.0',
                retryAt: null,
              ),
              logger: logger,
            ),
            logger,
          );
          addTearDown(favorites.close);
          await database.addFavorite(
            SavedPackage(
              name: 'an_example_package_with_a_long_pub_dev_name',
              version: '9.9.9+123456',
              savedAt: DateTime.utc(2026, 12, 7),
            ),
          );
          await favorites.check();

          final loc = lookupAppLocalizations(locale);
          final router = createAppRouter(initialLocation: '/favorites');
          addTearDown(router.dispose);
          await tester.pumpWidget(
            MultiRepositoryProvider(
              providers: [
                RepositoryProvider<AppLogger>.value(value: logger),
                RepositoryProvider<AppDataTransfer>.value(
                  value: AppDataTransfer(database, logger),
                ),
                RepositoryProvider<FavoriteNotifications>.value(
                  value: FavoriteNotifications(),
                ),
              ],
              child: BlocProvider.value(
                value: favorites,
                child: MaterialApp.router(
                  theme: lightmode,
                  darkTheme: darkmode,
                  themeMode: theme,
                  locale: locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  routerConfig: router,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: const TextScaler.linear(1.6)),
                    child: child!,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.text(loc.favoriteSavedVersion('9.9.9+123456')),
            findsOneWidget,
          );
          expect(find.text(loc.favoriteUpdateAvailable), findsOneWidget);
          final savedVersion = find.text(
            loc.favoriteSavedVersion('9.9.9+123456'),
          );
          final favoriteCard = find.ancestor(
            of: savedVersion,
            matching: find.byType(CustomContainer),
          );
          final compactFavorite = tester.getRect(favoriteCard);
          expect(
            tester.widget<Text>(savedVersion).style!.color,
            theme == ThemeMode.light ? Colors.black : Colors.white,
          );
          final heart = find.widgetWithIcon(IconButton, Icons.favorite);
          expect(
            tester.widget<IconButton>(heart).color,
            Theme.of(tester.element(heart)).colorScheme.error,
          );
          final navigation = tester.widget<NavigationBar>(
            find.byType(NavigationBar),
          );
          expect(
            navigation.destinations.cast<NavigationDestination>().map(
              (destination) => destination.label,
            ),
            [loc.home, loc.favorites, loc.projects, loc.settings],
          );
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.text(loc.settings),
            ),
          );
          await tester.pumpAndSettle();

          final settingsCard = find.ancestor(
            of: find.text('Trelza PeekPub'),
            matching: find.byType(CustomContainer),
          );
          final compactSettings = tester.getRect(settingsCard);
          expect(compactSettings.topLeft, compactFavorite.topLeft);
          expect(compactSettings.width, compactFavorite.width);

          final notification = find.text(loc.favoriteNotificationSetting);
          await tester.ensureVisible(notification);
          await tester.pumpAndSettle();
          expect(notification.hitTestable(), findsOneWidget);
          expect(
            tester.widget<Switch>(find.byType(Switch)).materialTapTargetSize,
            MaterialTapTargetSize.shrinkWrap,
          );
          expect(find.text(loc.importData), findsOneWidget);
          expect(find.text(loc.exportData), findsOneWidget);
          expect(tester.takeException(), isNull);

          if (locale.languageCode == 'en' && theme == ThemeMode.light) {
            await tester.binding.setSurfaceSize(const Size(1440, 800));
            await tester.pumpAndSettle();
            final wideSettings = tester.getRect(settingsCard);
            router.goNamed('favorites');
            await tester.pumpAndSettle();
            final wideFavorite = tester.getRect(favoriteCard);
            expect(wideSettings.left, wideFavorite.left);
            expect(wideSettings.right, wideFavorite.right);
          }
        },
      );
    }
  }
}
