import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_loading_indicator/m3e_loading_indicator.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/home.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/package_search.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';

void main() {
  for (final search in [false, true]) {
    testWidgets(
      'pagination stays in the ${search ? "search" : "Home"} footer',
      (tester) async {
        final repository = _Packages()..hasMore = true;
        await tester.pumpWidget(_app(repository, search: search));
        if (search) {
          await tester.enterText(find.byType(TextField), 'query');
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await tester.pumpAndSettle();
        final list = find.byType(ListView);
        final controller = tester.widget<ListView>(list).controller!;
        final more = find.text('Load more');
        await tester.scrollUntilVisible(
          more,
          400,
          scrollable: find.descendant(
            of: list,
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        final offset = controller.offset;
        final position = tester.getCenter(more);
        final spinner = find.byType(M3ELoadingIndicator);
        repository.pending = Completer<PackageListResult>();
        await tester.tap(more);
        await tester.pump();
        expect(more, findsNothing);
        expect(spinner, findsOneWidget);
        expect(tester.getCenter(spinner), position);
        expect(controller.offset, offset);

        repository.pending!.complete(const PackageListFailure('offline'));
        await tester.pumpAndSettle();
        expect(spinner, findsNothing);
        final retry = find.text('Retry');
        await tester.ensureVisible(retry);
        await tester.pumpAndSettle();
        repository.pending = Completer<PackageListResult>();
        await tester.tap(retry);
        await tester.pump();
        expect(find.descendant(of: list, matching: spinner), findsOneWidget);
        repository.pending!.complete(
          PackageListPage(packages: const [PackageInfo(name: 'next_result')]),
        );
        await tester.pumpAndSettle();
        expect(spinner, findsNothing);
        expect(controller.offset, offset);
        await tester.ensureVisible(find.text('next_result'));
        expect(find.text('next_result'), findsOneWidget);
      },
    );
  }

  testWidgets('chips reset scroll and ignore active selection', (tester) async {
    final repository = _Packages();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    expect(_chip(tester, PackageCategory.latest).selected, isTrue);
    expect(find.byType(TextField), findsNothing);
    final appBar = find.byType(AppBar);
    final search = find.descendant(of: appBar, matching: find.text('Search'));
    final chips = find.descendant(
      of: appBar,
      matching: find.byType(ChoiceChip),
    );
    expect(chips, findsNWidgets(5));
    expect(
      tester.getTopLeft(find.byType(CustomContainer).first).dy,
      tester.getBottomLeft(appBar).dy,
    );
    final searchPosition = tester.getTopLeft(search);
    final chipsPosition = tester.getTopLeft(chips.first);
    final list = find.byType(ListView);
    await tester.drag(list, const Offset(0, -500));
    await tester.pumpAndSettle();
    final controller = tester.widget<ListView>(list).controller!;
    expect(controller.offset, greaterThan(0));
    expect(tester.getTopLeft(search), searchPosition);
    expect(tester.getTopLeft(chips.first), chipsPosition);
    await tester.tap(find.byKey(const ValueKey(PackageCategory.trending)));
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
    expect(repository.requests.last, (PackageCategory.trending, ''));
    expect(_chip(tester, PackageCategory.trending).selected, isTrue);
    final count = repository.requests.length;
    await tester.tap(find.byKey(const ValueKey(PackageCategory.trending)));
    await tester.pumpAndSettle();
    expect(repository.requests, hasLength(count));
  });

  for (final locale in ['en', 'es', 'hi', 'ml']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'all chips fit $locale $brightness at narrow width and large text',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(320, 700));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          final repository = _Packages()..empty = true;
          await tester.pumpWidget(
            _app(
              repository,
              locale: locale,
              brightness: brightness,
              scale: 1.6,
            ),
          );
          await tester.pumpAndSettle();
          for (final category in PackageCategory.values) {
            final chip = find.byKey(ValueKey(category));
            await tester.ensureVisible(chip);
            await tester.pumpAndSettle();
            await tester.tap(chip);
            await tester.pumpAndSettle();
            expect(_chip(tester, category).selected, isTrue);
            expect(repository.requests.last.$1, category);
            expect(tester.takeException(), isNull);
          }
          final context = tester.element(find.byType(Home));
          expect(
            find.text(AppLocalizations.of(context)!.categoryEmpty),
            findsOneWidget,
          );
        },
      );
    }
  }

  testWidgets('focused chips support keyboard selection', (tester) async {
    final repository = _Packages();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    // Toolbar buttons and chips participate in normal focus traversal.
    for (var count = 0; count < 15; count++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focus = FocusManager.instance.primaryFocus?.context;
      if (focus != null &&
          focus.findAncestorWidgetOfExactType<ChoiceChip>()?.key ==
              const ValueKey(PackageCategory.trending)) {
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        break;
      }
    }
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<ChoiceChip>(),
      isNotNull,
    );
    expect(_chip(tester, PackageCategory.trending).selected, isTrue);
    expect(repository.requests.last.$1, PackageCategory.trending);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading and failure retain chips and retry selected category', (
    tester,
  ) async {
    final repository = _Packages()..pending = Completer<PackageListResult>();
    await tester.pumpWidget(_app(repository));
    await tester.pump();
    expect(
      tester.getCenter(find.byType(M3ELoadingIndicator)),
      tester.getCenter(find.byType(M3EPullToRefreshIndicator)),
    );
    expect(find.byType(ChoiceChip), findsNWidgets(5));
    repository.pending!.complete(const PackageListFailure('offline'));
    await tester.pumpAndSettle();
    repository.pending = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.requests, hasLength(2));
    repository.pending = Completer<PackageListResult>();
    await tester.tap(find.byKey(const ValueKey(PackageCategory.trending)));
    await tester.pump();
    repository.pending!.complete(const PackageListFailure('offline'));
    await tester.pumpAndSettle();
    expect(_chip(tester, PackageCategory.trending).selected, isTrue);
    repository.pending = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repository.requests.last.$1, PackageCategory.trending);
  });

  testWidgets('pull refresh waits for the selected category on an empty list', (
    tester,
  ) async {
    final repository = _Packages()..empty = true;
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey(PackageCategory.trending)));
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.replay_rounded), findsNothing);
    expect(find.byType(Image), findsNothing);

    repository.pending = Completer<PackageListResult>();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 350));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(repository.requests, hasLength(3));
    expect(repository.requests.last, (PackageCategory.trending, ''));
    expect(repository.refreshRequests, 1);
    expect(find.byType(M3EContainedLoadingIndicator), findsOneWidget);

    repository.pending!.complete(PackageListPage(packages: const []));
    await tester.pumpAndSettle();
    expect(find.byType(M3EContainedLoadingIndicator), findsNothing);
    expect(_chip(tester, PackageCategory.trending).selected, isTrue);
  });
}

ChoiceChip _chip(WidgetTester tester, PackageCategory category) =>
    tester.widget<ChoiceChip>(find.byKey(ValueKey(category)));

Widget _app(
  _Packages repository, {
  bool search = false,
  String locale = 'en',
  Brightness brightness = Brightness.light,
  double scale = 1,
}) => RepositoryProvider<PackageRepository>.value(
  value: repository,
  child: MaterialApp(
    locale: Locale(locale),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: ThemeData(brightness: brightness),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: search
        ? PackageSearch(onPackageSelected: (_) {})
        : Home(onPackageSelected: (_) {}, onSearch: () {}),
  ),
);

class _Packages implements PackageRepository {
  final requests = <(PackageCategory?, String)>[];
  bool empty = false;
  bool hasMore = false;
  int refreshRequests = 0;
  Completer<PackageListResult>? pending;

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    PackageCategory? category = PackageCategory.latest,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) async {
    requests.add((category, searchQuery));
    if (refreshMetadata) refreshRequests++;
    return pending?.future ??
        Future.value(
          PackageListPage(
            continuation: hasMore
                ? Uri.parse('https://pub.dev/api/search?page=2')
                : null,
            packages: [
              if (!empty)
                for (var index = 0; index < 30; index++)
                  PackageInfo(
                    name: '${category?.name} $searchQuery package $index',
                    latestVersion: '1.0.0',
                  ),
            ],
          ),
        );
  }
}
