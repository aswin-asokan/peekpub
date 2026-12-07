import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/list_card.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  testWidgets('package route keeps Home query, results and scroll position', (
    tester,
  ) async {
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
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'query');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final list = find.byType(ListView);
    await tester.binding.setSurfaceSize(const Size(1440, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(TextField));
    expect(field.width, 840);
    final card = find
        .descendant(
          of: find.byType(ListCard).first,
          matching: find.byType(GestureDetector),
        )
        .first;
    expect(tester.getRect(card).center.dx, field.center.dx);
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
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(details.names, [name]);

    await tester.pageBack();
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
    expect(home.queries, ['', 'query']);
    final logs = await logger.snapshot();
    expect(logs, contains('INFO  Navigation: launch -> home'));
    expect(logs, contains('INFO  Navigation: home -> package'));
    expect(logs, contains('INFO  Navigation: package -> home'));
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
                  .copyWith(textScaler: TextScaler.linear(1.6)),
              child: child!,
            ),
            routerConfig: router,
          ),
        ),
      );

      await tester.pump();
      details.pending.single.complete(_metadata());
      await tester.pumpAndSettle();
      expect(find.text('Jan 01, 2025'), findsOneWidget);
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

PackageDetails _metadata() => PackageDetails(
  version: '1.2.3-beta.12345+678910',
  description: 'A long package description for a narrow screen',
  isDiscontinued: true,
  pubDevLink: 'https://pub.dev/packages/example',
  documentationLink: 'https://pub.dev/documentation/example/latest/',
  publishedDate: '2025-01-01T12:00:00Z',
  sdkVersion: '^3.14.2',
  flutterVersion: '>=3.50.2',
  platforms: ['windows', 'android', 'ios', 'web', 'macos', 'linux'],
);

class _Packages implements PackageRepository {
  final queries = <String>[];

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) async {
    queries.add(searchQuery);
    return PackageListPage(
      packages: List.generate(
        30,
        (index) => PackageInfo(
          name: '$searchQuery package $index',
          latestVersion: '1.2.3',
        ),
      ),
    );
  }
}

class _PendingDetails implements PackageDetailsRepository {
  final names = <String>[];
  final pending = <Completer<PackageDetails?>>[];

  @override
  Future<PackageDetails?> fetchPackageInfo(String packageName) {
    names.add(packageName);
    final result = Completer<PackageDetails?>();
    pending.add(result);
    return result.future;
  }
}
