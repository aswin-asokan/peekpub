import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_loading_indicator/m3e_loading_indicator.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/list_card.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

import '../platform_variants.dart';

void main() {
  testWidgets(
    'width thresholds, rapid replacement and resizing retain one list and detail request',
    (tester) async {
      final home = _Packages();
      final details = _PendingDetails();
      final router = createAppRouter();
      addTearDown(router.dispose);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<PackageRepository>.value(value: home),
            RepositoryProvider<PackageDetailsRepository>.value(value: details),
          ],
          child: MaterialApp.router(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      for (final width in [599, 600, 800, 959, 960]) {
        await tester.binding.setSurfaceSize(
          Size(width.toDouble(), width == 600 ? 320 : 800),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(NavigationRail),
          width >= 600 ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(NavigationBar),
          width < 600 ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Select a package to view its details.'),
          width >= 960 ? findsOneWidget : findsNothing,
        );
      }
      expect(home.queries, ['']);
      expect(details.names, isEmpty);
      await tester.tap(find.text(' package 0'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(' package 1'));
      await tester.pump();
      await tester.tap(find.text(' package 1').first);
      await tester.pump();
      expect(details.names, [' package 0', ' package 1']);
      details.pending.last.complete(_metadata());
      await tester.pumpAndSettle();
      details.pending.first.complete(null);
      await tester.pumpAndSettle();
      final page = find.byType(PackagePage);
      final element = tester.element(page);
      expect(tester.widget<PackagePage>(page).packageName, ' package 1');
      expect(find.text('Cannot fetch package info'), findsNothing);
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpAndSettle();
      expect(find.byType(ListCard), findsNothing);
      expect(tester.element(page), same(element));
      await tester.binding.setSurfaceSize(const Size(1440, 800));
      await tester.pumpAndSettle();
      expect(tester.element(page), same(element));
      expect(find.byType(ListCard), findsWidgets);
      expect(details.names, hasLength(2));
      expect(home.queries, ['']);
      final trending = find.byKey(const ValueKey(PackageCategory.trending));
      await tester.ensureVisible(trending);
      await tester.pumpAndSettle();
      await tester.tap(trending);
      await tester.pumpAndSettle();
      expect(page, findsNothing);
      expect(
        find.text('Select a package to view its details.'),
        findsOneWidget,
      );
    },
    variant: mobileAndDesktop,
  );

  testWidgets(
    'Favorites opens with release details and restores its tab after details',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(340, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final database = FavoritesDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final logger = AppLogger(_NavigationLogStore());
      var releaseChecks = 0;
      final favorites = FavoritesCubit(
        database,
        FavoriteUpdateChecker(
          database: database,
          readRelease: (_) async {
            releaseChecks++;
            return (
              release: (
                status: PackageReleaseStatus.found,
                version: '2.1.0',
                retryAt: null,
              ),
              publishedAt: null,
              discontinued: false,
            );
          },
          logger: logger,
        ),
        logger,
      );
      addTearDown(favorites.close);
      await favorites.reload();

      final details = _PendingDetails();
      final router = createAppRouter(
        initialLocation: '/packages/sample_package',
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<PackageRepository>.value(value: _Packages()),
            RepositoryProvider<PackageDetailsRepository>.value(value: details),
          ],
          child: BlocProvider.value(
            value: favorites,
            child: MaterialApp.router(
              theme: lightmode,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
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
      await tester.pump();
      const name = 'sample_package';
      final entry = PackageDetails(
        pubDevLink: 'https://pub.dev/packages/sample_package',
        documentationLink:
            'https://pub.dev/documentation/sample_package/latest/',
        version: '2.0.0',
        stableRelease: (
          version: '2.0.0',
          checkedAt: DateTime.utc(2026, 12, 7),
          publishedAt: null,
          discontinued: true,
        ),
        platforms: [],
      );
      details.pending.single.complete(entry);
      await tester.pumpAndSettle();
      final detailsCard = tester.getRect(find.byType(CustomContainer).first);
      final addHeart = find.widgetWithIcon(
        IconButton,
        Symbols.favorite_rounded,
      );
      expect(
        tester.widget<IconButton>(addHeart).color,
        Theme.of(tester.element(addHeart)).colorScheme.error,
      );
      await tester.tap(find.byTooltip('Add $name to favorites'));
      await tester.pumpAndSettle();
      expect(favorites.state.packages?.single.savedVersion, '2.0.0');

      router.goNamed('favorites');
      await tester.pumpAndSettle();
      final loc = lookupAppLocalizations(const Locale('en'));
      final savedVersion = find.text('v2.0.0');
      expect(savedVersion, findsOneWidget);
      expect(find.text(loc.discontinued), findsOneWidget);
      expect(find.text(loc.packageUpToDate), findsWidgets);
      expect(
        find.text(
          loc.lastChecked(
            tester
                .element(savedVersion)
                .formatShortDate(entry.stableRelease!.checkedAt),
          ),
        ),
        findsOneWidget,
      );
      expect(releaseChecks, 0);
      final favoriteCard = tester.getRect(
        find.ancestor(of: savedVersion, matching: find.byType(InkWell)),
      );
      expect(favoriteCard.left, detailsCard.left);
      expect(favoriteCard.width, detailsCard.width);
      expect(find.byIcon(Symbols.refresh_rounded), findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 360));
      await tester.pumpAndSettle();
      expect(releaseChecks, 1);
      expect(find.text('v2.0.0 \u2192 v2.1.0'), findsOneWidget);
      expect(find.text(loc.discontinued), findsNothing);
      await tester.tap(find.text(name));
      await tester.pump();
      expect(details.names, [name, name]);
      details.pending.last.complete(entry);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/favorites');
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      final markUpdated = find.widgetWithText(
        OutlinedButton,
        loc.markPackageUpdated,
      );
      // At large text scales the refresh notice can cover the update action.
      await tester.pump(
        tester.widget<SnackBar>(find.byType(SnackBar)).duration,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(markUpdated);
      await tester.pumpAndSettle();
      expect(markUpdated.hitTestable(), findsOneWidget);
      await tester.tap(markUpdated);
      await tester.pumpAndSettle();
      expect(favorites.state.packages?.single.savedVersion, '2.1.0');
      expect(find.text('v2.1.0'), findsOneWidget);
      expect(markUpdated, findsNothing);
      await tester.binding.setSurfaceSize(const Size(1440, 800));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pump();
      details.pending.last.complete(entry);
      await tester.pumpAndSettle();
      expect(find.byType(CustomScrollView), findsWidgets);
      await tester.tap(
        find.descendant(
          of: find.byType(PackagePage),
          matching: find.byTooltip('Remove $name from favorites'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PackagePage), findsNothing);
      expect(find.text(loc.selectPackage), findsOneWidget);
      expect(
        find.text('Save a package from its details page to find it here.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
    variant: mobileAndDesktop,
  );

  testWidgets('Android Back confirms before closing from a root tab', (
    tester,
  ) async {
    final router = createAppRouter(initialLocation: '/settings');
    addTearDown(router.dispose);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var closeRequests = 0;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') closeRequests++;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      MaterialApp.router(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    final prompt = find.text('Press back again to close the app');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(prompt, findsOneWidget);
    expect(closeRequests, 0);
    expect(router.routeInformationProvider.value.uri.path, '/settings');

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(prompt, findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(prompt, findsOneWidget);
    expect(closeRequests, 0);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(closeRequests, 1);
    expect(prompt, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('search debounces typing and Back preserves Search and Home', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final home = _Packages();
    final details = _PendingDetails();
    final logger = AppLogger(_NavigationLogStore());
    final router = createAppRouter(logger: logger);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<PackageRepository>.value(value: home),
          RepositoryProvider<PackageDetailsRepository>.value(value: details),
        ],
        child: MaterialApp.router(
          theme: lightmode,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final appBar = find.byType(AppBar);
    final navBar = find.byType(NavigationBar);
    final searchLauncher = find.descendant(
      of: appBar,
      matching: find.text('Search'),
    );
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 0);
    expect(
      tester.getBottomLeft(searchLauncher).dy,
      lessThan(
        tester
            .getTopLeft(find.byKey(const ValueKey(PackageCategory.latest)))
            .dy,
      ),
    );
    final trending = find.byKey(const ValueKey(PackageCategory.trending));
    await tester.ensureVisible(trending);
    await tester.pumpAndSettle();
    await tester.tap(trending);
    await tester.pumpAndSettle();
    final list = find.byType(ListView);
    await tester.drag(list, const Offset(0, -400));
    await tester.pumpAndSettle();
    final homeScroll = tester.widget<ListView>(list).controller!;
    final homeOffset = homeScroll.offset;
    expect(homeOffset, greaterThan(0));
    final launcherRect = tester.getRect(
      find.descendant(
        of: find.byType(ToolbarSearchField),
        matching: find.byType(TextButton),
      ),
    );
    expect(launcherRect.width, 370);
    expect(launcherRect.height, 56);
    expect(tester.widget<Text>(searchLauncher).textAlign, TextAlign.center);
    expect(tester.getCenter(searchLauncher).dx, launcherRect.center.dx);

    final searchField = find.descendant(
      of: appBar,
      matching: find.byType(TextField),
    );
    await tester.tap(searchLauncher);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final fieldSizeDuringTransition = tester.getSize(searchField);
    expect(fieldSizeDuringTransition.width, greaterThan(launcherRect.width));
    expect(fieldSizeDuringTransition.width, lessThan(380));
    expect(fieldSizeDuringTransition.height, launcherRect.height);
    await tester.pumpAndSettle();
    expect(find.byType(ChoiceChip), findsNothing);
    expect(navBar, findsNothing);
    expect(searchField, findsOneWidget);
    expect(tester.getSize(searchField), Size(380, launcherRect.height));
    final input = tester.widget<TextField>(searchField);
    expect(input.textAlign, TextAlign.start);
    expect(input.controller!.text, isEmpty);
    expect(find.text('Search'), findsNothing);
    final paintedField = InputDecorator.containerOf(
      tester.element(find.byType(EditableText)),
    )!;
    expect(paintedField.size.height, launcherRect.height);
    expect(
      tester
          .widget<Material>(
            find.descendant(of: appBar, matching: find.byType(Material)).first,
          )
          .color,
      Theme.of(tester.element(appBar)).scaffoldBackgroundColor,
    );
    expect(home.queries, ['', '']);
    await tester.enterText(find.byType(TextField), 'q');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(home.queries, ['', '']);
    expect(find.text('Enter at least 2 characters to search.'), findsNothing);
    expect(find.byType(M3ELoadingIndicator), findsNothing);
    await tester.enterText(find.byType(TextField), 'qu');
    await tester.pump();
    expect(find.byType(M3ELoadingIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    expect(home.queries, ['', '']);
    await tester.enterText(find.byType(TextField), 'query');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 499));
    expect(home.queries, ['', '']);
    expect(find.byType(M3ELoadingIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final card = find.descendant(
      of: find.byType(ListCard).first,
      matching: find.byType(CustomContainer),
    );
    expect(tester.getRect(card).left, tester.getRect(searchField).left);
    expect(tester.getRect(card).right, tester.getRect(searchField).right);

    await tester.binding.setSurfaceSize(const Size(1440, 800));
    await tester.pumpAndSettle();
    final field = tester.getRect(searchField);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(field.size, Size(520, launcherRect.height));
    expect(find.text('Select a package to view its details.'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Results')).dy,
      greaterThan(field.bottom),
    );
    expect(
      tester.widget<Text>(find.text('Results')).style?.color,
      lightmode.colorScheme.onSurface,
    );
    expect(tester.getRect(card).left, field.left);
    expect(tester.getRect(card).right, field.right);
    expect(tester.getRect(find.text('Results')).left, field.left);
    await tester.drag(list, const Offset(0, -600));
    await tester.pumpAndSettle();
    final controller = tester.widget<ListView>(list).controller!;
    final offset = controller.offset;
    expect(offset, greaterThan(0));
    final selected = find.textContaining('query package ').hitTestable().first;
    final name = tester.widget<Text>(selected).data!;
    await tester.tap(selected);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PackagePage), findsOneWidget);
    expect(find.byType(M3ELoadingIndicator), findsOneWidget);
    expect(details.names, [name]);

    await tester.tap(
      find.descendant(
        of: find.byType(PackagePage),
        matching: find.byType(CloseButton),
      ),
    );
    await tester.pumpAndSettle();
    details.pending.single.complete(_metadata());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'query',
    );
    expect(tester.widget<ListView>(list).controller, same(controller));
    expect(controller.offset, offset);
    expect(find.text(name), findsOneWidget);
    expect(home.queries, ['', '', 'query']);
    expect(home.categories, [
      PackageCategory.latest,
      PackageCategory.trending,
      null,
    ]);
    await tester.binding.setSurfaceSize(const Size(400, 800));
    await tester.pumpAndSettle();
    final clearSearch = find.byTooltip('Clear search');
    expect(clearSearch, findsOneWidget);
    await tester.tap(clearSearch);
    await tester.pumpAndSettle();
    expect(input.controller!.text, isEmpty);
    expect(clearSearch, findsNothing);
    expect(find.byType(ListCard), findsNothing);
    expect(find.text('Results'), findsNothing);
    expect(home.queries, hasLength(3));
    await tester.tap(
      find.descendant(of: searchField, matching: find.byTooltip('Back')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(tester.widget<ListView>(list).controller, same(homeScroll));
    expect(homeScroll.offset, homeOffset);
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(const ValueKey(PackageCategory.trending)),
          )
          .selected,
      isTrue,
    );
    await tester.tap(
      find.descendant(of: navBar, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/settings');
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 3);
    expect(find.byType(BackButton), findsNothing);
    expect(
      tester
          .widget<Material>(
            find.descendant(of: appBar, matching: find.byType(Material)).first,
          )
          .color,
      Theme.of(tester.element(appBar)).scaffoldBackgroundColor,
    );
    await tester.tap(find.descendant(of: navBar, matching: find.text('Home')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');
    expect(tester.widget<NavigationBar>(navBar).selectedIndex, 0);
    await tester.tap(searchLauncher);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(const ValueKey(PackageCategory.trending)),
          )
          .selected,
      isTrue,
    );
    expect(homeScroll.offset, homeOffset);
    expect(home.queries, hasLength(3));
    final logs = await logger.snapshot();
    expect(logs, contains('INFO  Navigation: launch -> home'));
    expect(logs, contains('INFO  Navigation: home -> search'));
    expect(logs, contains('INFO  Navigation: search -> package'));
    expect(logs, contains('INFO  Navigation: package -> search'));
    expect(logs, contains('INFO  Navigation: search -> home'));
    expect(logs, isNot(contains(name)));
  });

  testWidgets(
    'details renders metadata at narrow width and returns on failure',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final details = _PendingDetails();
      final router = createAppRouter(initialLocation: '/packages/example');
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<PackageDetailsRepository>.value(value: details),
            RepositoryProvider<PackageRepository>.value(value: _Packages()),
          ],
          child: MaterialApp.router(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: child!,
            ),
            routerConfig: router,
          ),
        ),
      );

      await tester.pump();
      details.pending.single.complete(_metadata());
      await tester.pumpAndSettle();
      expect(find.text('Updated on'), findsOneWidget);
      expect(find.text('1/1/25'), findsOneWidget);
      expect(find.text('Discontinued'), findsOneWidget);
      expect(find.text('v1.2.3-beta.12345+678910'), findsOneWidget);
      expect(details.names, ['example']);
      expect(find.text('^3.14.2'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pageBack();
      await tester.pumpAndSettle();
      router.go('/packages/example');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      details.pending.last.complete(null);
      await tester.pumpAndSettle();
      expect(find.text('Cannot fetch package info'), findsOneWidget);
      await tester.tap(find.text('Go Back'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/');
    },
  );

  for (final locale in AppLocalizations.supportedLocales) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'package release metadata fits $locale in ${mode.name} mode',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 800));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final now = DateTime.now().toUtc();
          final listDate = now.subtract(const Duration(days: 120));
          final detailDate = now.subtract(const Duration(days: 10));
          final details = _PendingDetails();
          final router = createAppRouter();
          addTearDown(router.dispose);

          await tester.pumpWidget(
            MultiRepositoryProvider(
              providers: [
                RepositoryProvider<PackageRepository>.value(
                  value: _Packages(publishedAt: listDate),
                ),
                RepositoryProvider<PackageDetailsRepository>.value(
                  value: details,
                ),
              ],
              child: MaterialApp.router(
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: lightmode,
                darkTheme: darkmode,
                themeMode: mode,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(2)),
                  child: child!,
                ),
                routerConfig: router,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final firstCard = find.byType(ListCard).first;
          final loc = AppLocalizations.of(tester.element(firstCard))!;
          final cardDate = find.descendant(
            of: firstCard,
            matching: find.text(loc.updatedOnDate(listDate)),
          );
          expect(cardDate, findsOneWidget);
          expect(find.text(loc.moderateMaintenance), findsWidgets);
          expect(find.byTooltip(loc.maintenanceBasedOnRelease), findsWidgets);
          expect(tester.takeException(), isNull);

          await tester.tap(find.text(' package 0'));
          await tester.pump();
          details.pending.single.complete(
            _metadata(publishedAt: detailDate, isDiscontinued: false),
          );
          await tester.pumpAndSettle();
          expect(find.text(loc.updatedOn), findsOneWidget);
          expect(find.text(loc.packageReleaseDate(detailDate)), findsOneWidget);
          expect(find.text(loc.goodMaintenance), findsOneWidget);
          expect(find.byTooltip(loc.maintenanceBasedOnRelease), findsOneWidget);
          expect(find.text('v1.2.3-beta.12345+678910'), findsOneWidget);
          expect(find.text('v1.2.3'), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

class _NavigationLogStore implements LogStore {
  final _contents = <String, String>{};

  @override
  Future<List<String>> days() async => _contents.keys.toList();

  @override
  Future<void> append(String day, String line) async {
    _contents.update(day, (contents) => contents + line, ifAbsent: () => line);
  }

  @override
  Future<String> read(String day) async => _contents[day]!;

  @override
  Future<void> delete(String day) async => _contents.remove(day);
}

PackageDetails _metadata({DateTime? publishedAt, bool isDiscontinued = true}) =>
    PackageDetails(
      version: '1.2.3-beta.12345+678910',
      description: 'A long package description for a narrow screen',
      isDiscontinued: isDiscontinued,
      pubDevLink: 'https://pub.dev/packages/example',
      documentationLink: 'https://pub.dev/documentation/example/latest/',
      publishedAt: publishedAt ?? DateTime.utc(2025, 1, 1, 12),
      sdkVersion: '^3.14.2',
      flutterVersion: '>=3.50.2',
      platforms: ['windows', 'android', 'ios', 'web', 'macos', 'linux'],
    );

class _Packages implements PackageRepository {
  _Packages({this.publishedAt});

  final DateTime? publishedAt;
  final queries = <String>[];
  final categories = <PackageCategory?>[];

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    PackageCategory? category = PackageCategory.latest,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) async {
    queries.add(searchQuery);
    categories.add(category);
    return PackageListPage(
      packages: List.generate(
        30,
        (index) => PackageInfo(
          name: '$searchQuery package $index',
          latestVersion: '1.2.3',
          publishedAt: publishedAt,
        ),
      ),
    );
  }
}

class _PendingDetails implements PackageDetailsRepository {
  final names = <String>[];
  final pending = <Completer<PackageDetails?>>[];

  @override
  Future<PackageDetails?> fetchPackageInfo(
    String packageName, {
    bool refresh = false,
  }) {
    names.add(packageName);
    final result = Completer<PackageDetails?>();
    pending.add(result);
    return result.future;
  }
}
