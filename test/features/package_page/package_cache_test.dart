import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/package_page/data/package_score_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

http.Response _package(int release) => http.Response(
  jsonEncode({
    'name': 'example',
    'latest': {
      'version': '$release.0.0',
      'pubspec': {'description': 'Description $release'},
    },
  }),
  200,
);

void main() {
  testWidgets('only selection starts the five-minute details cache', (
    tester,
  ) async {
    var calls = 0;
    final client = MockClient((request) async {
      switch (request.url.path) {
        case '/api/packages':
          return http.Response(
            '{"packages":[{"name":"example","latest":{"version":"1.0.0"}}]}',
            200,
          );
        case '/api/search':
          return http.Response('{"packages":[{"package":"example"}]}', 200);
        default:
          return _package(++calls);
      }
    });
    addTearDown(client.close);
    final home = PackageService(client);
    final details = PubDevService(client);
    await home.fetchPackages(searchQuery: '');
    await home.fetchPackages(searchQuery: 'example');
    expect(calls, 0);
    await tester.pump(const Duration(minutes: 4));
    final original = await details.fetchPackageInfo('example');
    expect(original!.description, 'Description 1');
    expect(calls, 1);
    await tester.pump(const Duration(minutes: 4));
    await home.fetchPackages(searchQuery: '', refreshMetadata: true);
    expect(await details.fetchPackageInfo('example'), same(original));
    expect(calls, 1);
    expect(
      (await details.fetchReleaseMetadata('example')).release.version,
      '2.0.0',
    );
    expect(await details.fetchPackageInfo('example'), same(original));
    await tester.pump(const Duration(minutes: 1));
    expect((await details.fetchPackageInfo('example'))!.version, '3.0.0');
    expect(calls, 3);
  });

  test('concurrent selections share one detail request', () async {
    final reply = Completer<http.Response>();
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      return reply.future;
    });
    addTearDown(client.close);
    final service = PubDevService(client);
    final first = service.fetchPackageInfo('example');
    final second = service.fetchPackageInfo('example');
    reply.complete(_package(1));
    expect((await first)?.version, '1.0.0');
    expect((await second)?.version, '1.0.0');
    expect(calls, 1);
  });

  test('failed requests stay retryable and least recently used details are evicted', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      if (calls == 1) return http.Response('', 503);
      return _package(calls);
    });
    addTearDown(client.close);
    final service = PubDevService(client);
    expect(await service.fetchPackageInfo('item0'), isNull);
    for (var i = 0; i < 100; i++) {
      expect(await service.fetchPackageInfo('item$i'), isNotNull);
    }
    expect((await service.fetchPackageInfo('item0'))!.version, '2.0.0');
    await service.fetchPackageInfo('item100');
    await service.fetchPackageInfo('item0');
    expect(calls, 102);
    await service.fetchPackageInfo('item1');
    expect(calls, 103);
  });

  testWidgets(
    'reopening uses zero requests and manual refresh preserves last good data on failure',
    (tester) async {
      var metadata = 0;
      var scores = 0;
      var offline = false;
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/score')) {
          scores++;
          return offline
              ? http.Response('', 503)
              : http.Response('{"likeCount":${100 + scores}}', 200);
        }
        metadata++;
        return offline ? http.Response('', 503) : _package(metadata);
      });
      addTearDown(client.close);
      final service = PubDevService(client);
      final stats = PackageScoreService(client);
      Future<void> open(int id) async {
        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<PackageDetailsRepository>.value(
                value: service,
              ),
              RepositoryProvider<FetchPackageScore>.value(value: stats.fetch),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: PackagePage(
                key: ValueKey(id),
                packageName: 'example',
                packageDescription: 'Old list description',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await open(1);
      await open(2);
      expect((metadata, scores), (1, 1));
      expect(find.text('Description 1'), findsOneWidget);
      expect(find.text('101'), findsOneWidget);
      await tester.tap(find.byTooltip('Refresh package'));
      await tester.pumpAndSettle();
      expect((metadata, scores), (2, 2));
      expect(find.text('Description 2'), findsOneWidget);
      expect(find.text('102'), findsOneWidget);
      offline = true;
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 360),
      );
      await tester.pumpAndSettle();
      expect((metadata, scores), (3, 3));
      expect(find.text('Description 2'), findsOneWidget);
      expect(find.text('102'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      await open(3);
      expect((metadata, scores), (3, 3));
      expect(find.text('Description 2'), findsOneWidget);
    },
  );
}
