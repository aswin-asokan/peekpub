import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:http_parser/http_parser.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/package_search.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

const _search = '/api/search';
const _names = '/api/package-name-completion-data';

http.Response _result(String name) => http.Response(
  jsonEncode({
    'packages': [
      {'package': name},
    ],
  }),
  200,
);

PackageService _service(
  Future<http.Response> Function(Uri) send, {
  SharedPreferences? preferences,
}) {
  final client = MockClient((request) => send(request.url));
  addTearDown(client.close);
  return PackageService(client, preferences: preferences);
}

void main() {
  testWidgets(
    'page cache normalizes whitespace, expires and respects refresh',
    (tester) async {
      var requests = 0;
      final service = _service((url) async {
        if (url.path != _search) {
          throw StateError('unexpected metadata request');
        }
        return _result('result_${++requests}');
      });
      Future<String> name(String query, {bool refresh = false}) async {
        final page = await service.fetchPackages(
          searchQuery: query,
          refreshMetadata: refresh,
        ) as PackageListPage;
        return page.packages.single.name;
      }

      expect(await name('some   query'), 'result_1');
      expect(await name(' some query '), 'result_1');
      expect(await name('other'), 'result_2');
      expect(await name('some query', refresh: true), 'result_3');
      expect(await name('some query'), 'result_3');
      await tester.pump(const Duration(minutes: 5));
      expect(await name('some query'), 'result_4');
    },
  );

  test(
    'refresh invalidates cached continuation pages and empty pages',
    () async {
      var requests = 0;
      final service = _service((url) async {
        requests++;
        return http.Response('{"packages":[]}', 200);
      });
      final second = Uri.https('pub.dev', _search, {'q': 'pkg', 'page': '2'});
      for (var i = 0; i < 2; i++) {
        await service.fetchPackages(searchQuery: 'pkg');
        await service.fetchPackages(searchQuery: 'pkg', continuation: second);
      }
      expect(requests, 2);
      await service.fetchPackages(searchQuery: 'pkg', refreshMetadata: true);
      await service.fetchPackages(searchQuery: 'pkg', continuation: second);
      expect(requests, 4);
    },
  );

  testWidgets('429 retries once, doubles cooldown and resets on success', (
    tester,
  ) async {
    var attempts = 0;
    final service = _service((url) async {
      expectSync(url.path, '/api/packages');
      attempts++;
      return attempts == 3 || attempts == 5
          ? http.Response('{"packages":[]}', 200)
          : http.Response('', 429, headers: {'retry-after': 'invalid'});
    });
    final first = service.fetchPackages(searchQuery: '');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 999));
    expect(attempts, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(await first, isA<PackageListFailure>());
    expect(attempts, 2);
    await tester.pump(const Duration(seconds: 1));
    await service.fetchPackages(searchQuery: '');
    expect(attempts, 2);
    await tester.pump(const Duration(seconds: 1));
    expect(
      await service.fetchPackages(searchQuery: ''),
      isA<PackageListPage>(),
    );
    final again = service.fetchPackages(searchQuery: '', refreshMetadata: true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(await again, isA<PackageListPage>());
    expect(attempts, 5);
  });

  testWidgets('cancellation during Retry-After stops retry and fallback', (
    tester,
  ) async {
    var attempts = 0;
    final service = _service((url) async {
      attempts++;
      return http.Response('', 429, headers: {'retry-after': '2'});
    });
    final token = PackageRequestCancellation();
    final result = service.fetchPackages(
      searchQuery: 'pkg',
      cancellation: token,
    );
    await tester.pump();
    token.cancel();
    await tester.pump();
    expect(await result, isA<PackageListFailure>());
    await tester.pump(const Duration(seconds: 3));
    expect(attempts, 1);
  });

  testWidgets(
    'HTTP-date limits apply across queries and fallback ranks names locally',
    (tester) async {
      var searches = 0;
      var downloads = 0;
      final service = _service((url) async {
        if (url.path == _search) {
          searches++;
          if (searches > 1) return _result('remote');
          return http.Response(
            '',
            429,
            headers: {
              'retry-after': formatHttpDate(
                clock.now().add(const Duration(minutes: 1)),
              ),
            },
          );
        }
        if (url.path == _names) {
          downloads++;
          expect(url.hasQuery, isFalse);
          return http.Response(
            '{"packages":["my_http","http_client","http","http","../http"]}',
            200,
          );
        }
        throw StateError('unexpected metadata request');
      });
      final page =
          await service.fetchPackages(searchQuery: 'HTTP') as PackageListPage;
      expect(page.isFallback, isTrue);
      expect(page.packages.map((p) => p.name), [
        'http',
        'http_client',
        'my_http',
      ]);
      expect(page.continuation, isNull);
      final other = await service.fetchPackages(
        searchQuery: 'http client',
      ) as PackageListPage;
      expect(other.packages.single.name, 'http_client');
      expect(searches, 1);
      expect(downloads, 1);
      await tester.pump(const Duration(minutes: 1));
      final restored =
          await service.fetchPackages(searchQuery: 'HTTP') as PackageListPage;
      expect(restored.isFallback, isFalse);
      expect(restored.packages.single.name, 'remote');
    },
  );

  testWidgets(
    'completion cache survives restart, refreshes after eight hours and tolerates outages',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      var downloads = 0;
      PackageService create() => _service((url) async {
        if (url.path == _search) return http.Response('{"changed":[]}', 200);
        if (url.path == _names) {
          downloads++;
          if (downloads > 1) throw http.ClientException('offline');
          return http.Response('{"packages":["http"]}', 200);
        }
        throw StateError('unexpected metadata request');
      }, preferences: preferences);
      Future<void> check() async {
        final page =
            await create().fetchPackages(searchQuery: 'HTT') as PackageListPage;
        expect(page.packages.single.name, 'http');
        expect(page.isFallback, isTrue);
      }

      await check();
      await tester.pump(const Duration(hours: 7));
      await check();
      expect(downloads, 1);
      await tester.pump(const Duration(hours: 1));
      await check();
      expect(downloads, 2);
      expect(
        preferences.getString(preferences.getKeys().single),
        isNot(contains('HTT')),
      );
    },
  );

  test('concurrent fallback callers share a download and cancellation is independent', () async {
    final started = Completer<void>();
    final response = Completer<http.Response>();
    var downloads = 0;
    final service = _service((url) async {
      if (url.path == _search) throw http.ClientException('unavailable');
      if (url.path == _names) {
        downloads++;
        started.complete();
        return response.future;
      }
      throw StateError('unexpected metadata request');
    });
    final token = PackageRequestCancellation();
    final first = service.fetchPackages(searchQuery: 'ab', cancellation: token);
    await started.future;
    final second = service.fetchPackages(searchQuery: 'cd');
    token.cancel();
    expect(await first, isA<PackageListFailure>());
    response.complete(http.Response('{"packages":["abc","cde"]}', 200));
    expect((await second as PackageListPage).packages.single.name, 'cde');
    expect(downloads, 1);
  });

  test(
    'errors on categories and pagination never append unrelated names',
    () async {
      final service = _service((url) async {
        expectSync(url.path, anyOf(_search, '/api/packages'));
        return http.Response('', 503);
      });
      expect(
        await service.fetchPackages(searchQuery: ''),
        isA<PackageListFailure>(),
      );
      expect(
        await service.fetchPackages(
          searchQuery: 'pkg',
          continuation: Uri.https('pub.dev', _search, {
            'page': '2',
            'q': 'pkg',
          }),
        ),
        isA<PackageListFailure>(),
      );
    },
  );

  test(
    'a failed completion lookup never turns an outage into an empty search',
    () async {
      var downloads = 0;
      final service = _service((url) async {
        if (url.path == _names) downloads++;
        return http.Response('', 503);
      });
      for (final query in ['http', 'https']) {
        expect(
          await service.fetchPackages(searchQuery: query),
          isA<PackageListFailure>(),
        );
      }
      expect(downloads, 1);
    },
  );

  testWidgets('limited results offer retry and restore full search', (
    tester,
  ) async {
    var available = false;
    final service = _service((url) async {
      if (url.path == _search) {
        return available ? _result('full_result') : http.Response('', 503);
      }
      if (url.path == _names) {
        return http.Response('{"packages":["http"]}', 200);
      }
      throw StateError('unexpected metadata request');
    });
    await tester.pumpWidget(
      RepositoryProvider<PackageRepository>.value(
        value: service,
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: PackageSearch(onPackageSelected: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'htt');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    final loc = AppLocalizations.of(
      tester.element(find.byType(PackageSearch)),
    )!;
    expect(find.text(loc.limitedSearch), findsOneWidget);
    expect(find.text('http'), findsOneWidget);
    available = true;
    await tester.tap(find.text(loc.retry));
    await tester.pumpAndSettle();
    expect(find.text(loc.limitedSearch), findsNothing);
    expect(find.text('full_result'), findsOneWidget);
  });
}
