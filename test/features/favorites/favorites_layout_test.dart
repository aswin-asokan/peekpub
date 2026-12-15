import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_loading_indicator/m3e_loading_indicator.dart';
import 'package:material_symbols_icons/symbols.dart';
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
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/update_status_colors.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';

import '../platform_variants.dart';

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
                release: (
                  status: PackageReleaseStatus.found,
                  version: '10.0.0',
                  retryAt: null,
                ),
                publishedAt: DateTime.utc(2024),
                discontinued: false,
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
          final exerciseFilters =
              locale.languageCode == 'en' && theme == ThemeMode.light;
          if (exerciseFilters) {
            await favorites.add('current_package', '10.0.0');
          }
          await favorites.check();
          if (exerciseFilters) {
            await favorites.add('unchecked_package', '1.0.0');
          }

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
                        .copyWith(textScaler: const TextScaler.linear(2)),
                    child: child!,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          if (exerciseFilters) {
            final drag = await tester.startGesture(
              tester.getCenter(find.byType(M3EPullToRefreshIndicator)),
            );
            await drag.moveBy(const Offset(0, 30));
            await drag.moveBy(const Offset(0, 110));
            await tester.pump();
            expect(
              tester.getSize(find.byType(M3EContainedLoadingIndicator)),
              const Size.square(48),
            );
            await drag.cancel();
            await tester.pumpAndSettle();
          }

          final appBar = find.byType(AppBar);
          final launcher = find.text(loc.favoriteSearch);
          expect(tester.widget<Text>(launcher).textAlign, TextAlign.center);
          expect(find.byType(TextField), findsNothing);
          expect(
            find.descendant(of: appBar, matching: find.byType(ChoiceChip)),
            findsNWidgets(3),
          );
          expect(find.text('v9.9.9+123456 \u2192 v10.0.0'), findsOneWidget);
          final updateLabel = find.text(loc.packageUpdateAvailable);
          final statusContext = tester.element(updateLabel);
          final scheme = statusContext.colorScheme;
          final statusColors = statusContext.statusColors;
          final updatePalette = UpdateStatus.updateAvailable.colorsFor(
            statusColors,
          );
          expect(
            tester.widget<Text>(updateLabel).style?.color,
            updatePalette.foreground,
          );
          for (final label in [loc.packageUpToDate, loc.updatesAvailable]) {
            final chip = tester.widget<ChoiceChip>(
              find.widgetWithText(ChoiceChip, label),
            );
            expect(chip.onSelected, isNotNull);
            expect(chip.selected, isFalse);
          }
          final savedVersion = find.text('v9.9.9+123456 \u2192 v10.0.0');
          final favoriteCard = find.ancestor(
            of: savedVersion,
            matching: find.byType(InkWell),
          );
          expect(
            find.descendant(
              of: favoriteCard,
              matching: find.text(loc.lowMaintenance),
            ),
            findsOneWidget,
          );
          final compactFavorite = tester.getRect(favoriteCard);
          expect(compactFavorite.top, tester.getBottomLeft(appBar).dy);
          expect(
            tester.widget<Text>(savedVersion).style!.color,
            scheme.onSecondaryContainer,
          );
          final heart = find.widgetWithIcon(
            IconButton,
            Symbols.favorite_rounded,
          );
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
          expect(compactSettings.left, compactFavorite.left);
          expect(compactSettings.width, compactFavorite.width);

          final notificationSettings = find.text(loc.notificationSettings);
          await tester.ensureVisible(notificationSettings);
          await tester.pumpAndSettle();
          await tester.tap(notificationSettings);
          await tester.pumpAndSettle();
          final notification = find.text(loc.favoriteNotificationSetting);
          await tester.ensureVisible(notification);
          await tester.pumpAndSettle();
          expect(notification.hitTestable(), findsOneWidget);
          expect(
            tester.getSize(find.byType(Switch)).height,
            greaterThanOrEqualTo(kMinInteractiveDimension),
          );
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          final dataAndBackup = find.text(loc.dataAndBackup);
          await tester.ensureVisible(dataAndBackup);
          await tester.pumpAndSettle();
          await tester.tap(dataAndBackup);
          await tester.pumpAndSettle();
          expect(find.text(loc.importData), findsOneWidget);
          expect(find.text(loc.exportData), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();

          if (exerciseFilters) {
            await tester.binding.setSurfaceSize(const Size(1440, 800));
            await tester.pumpAndSettle();
            final wideSettings = tester.getRect(settingsCard);
            router.goNamed('favorites');
            await tester.pumpAndSettle();
            final wideFavorite = tester.getRect(favoriteCard);
            expect(wideSettings.left, wideFavorite.left);
            expect(wideSettings.right, wideFavorite.right);

            final search = find.byType(TextField);
            final current = find.widgetWithText(
              ChoiceChip,
              loc.packageUpToDate,
            );
            final updates = find.widgetWithText(
              ChoiceChip,
              loc.updatesAvailable,
            );
            final all = find.widgetWithText(
              ChoiceChip,
              loc.favoriteFilterAll(3),
            );
            expect(all, findsOneWidget);

            await tester.ensureVisible(current);
            await tester.pumpAndSettle();
            await tester.tap(current);
            await tester.pumpAndSettle();
            expect(find.text('current_package'), findsOneWidget);
            expect(find.text('unchecked_package'), findsNothing);
            expect(savedVersion, findsNothing);

            await tester.tap(launcher);
            await tester.pumpAndSettle();
            expect(tester.widget<TextField>(search).autofocus, isTrue);
            expect(find.text('current_package'), findsNothing);
            await tester.enterText(search, ' EXAMPLE ');
            await tester.pumpAndSettle();
            expect(find.text(loc.favoriteNoMatches), findsOneWidget);

            await tester.ensureVisible(updates);
            await tester.pumpAndSettle();
            await tester.tap(updates);
            await tester.pumpAndSettle();
            expect(savedVersion, findsOneWidget);
            expect(find.text('current_package'), findsNothing);

            await tester.tap(find.byTooltip(loc.clearSearch));
            await tester.pumpAndSettle();
            expect(savedVersion, findsNothing);
            await tester.ensureVisible(all);
            await tester.pumpAndSettle();
            await tester.tap(all);
            await tester.pumpAndSettle();
            await tester.enterText(search, 'unchecked');
            await tester.pumpAndSettle();
            expect(find.text('unchecked_package'), findsOneWidget);
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(launcher, findsOneWidget);
            expect(find.text('current_package'), findsOneWidget);
            expect(find.text(loc.markPackageUpdated), findsNothing);
            expect(find.text(loc.packageUpdateAvailable), findsNothing);
          }
        },
        variant: mobileAndDesktop,
      );
    }
  }
}
