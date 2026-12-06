import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/home.dart';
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

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<PackageRepository>.value(value: home),
          RepositoryProvider<PackageDetailsRepository>.value(value: details),
        ],
        child: const MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Home(),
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
  });

  testWidgets(
    'details renders metadata at narrow width and returns on failure',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final details = _PendingDetails();

      await tester.pumpWidget(
        RepositoryProvider<PackageDetailsRepository>.value(
          value: details,
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(1.6)),
              child: child!,
            ),
            home: const _DetailLauncher(),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      details.pending.single.complete(_metadata());
      await tester.pumpAndSettle();
      expect(find.text('Jan 01, 2025'), findsOneWidget);
      expect(find.text('^3.14.2'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      details.pending.last.complete(null);
      await tester.pumpAndSettle();
      expect(find.text('Cannot fetch package info'), findsOneWidget);
      await tester.tap(find.text('Go Back'));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
    },
  );
}

PackageDetails _metadata() => PackageDetails(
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
    required int page,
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
      hasMore: false,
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

class _DetailLauncher extends StatelessWidget {
  const _DetailLauncher();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PackagePage(
                packageName: 'A long package name for a narrow screen',
                packageVersion: '1.2.3-beta.12345+678910',
                packageDescription: 'Discontinued',
              ),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
  }
}
