import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

void main() {
  final modes = <PackageCategory?, Map<String, String>>{
    null: {},
    PackageCategory.latest: {},
    PackageCategory.flutterFavorites: {'q': 'is:flutter-favorite'},
    PackageCategory.trending: {'sort': 'trending'},
    PackageCategory.topFlutter: {'q': 'sdk:flutter'},
    PackageCategory.topDart: {'q': 'sdk:dart'},
  };
  for (final mode in modes.entries) {
    for (final text in ['', 'http & client']) {
      test(
        '${mode.key?.name ?? 'no category'} preserves the query on both pages',
        () async {
          final expected = {...mode.value};
          if (text.isNotEmpty) {
            expected['q'] = [text, expected['q']].whereType<String>().join(' ');
          }
          var pages = 0;
          final latest = mode.key == PackageCategory.latest && text.isEmpty;
          final path = latest ? '/api/packages' : '/api/search';
          final client = MockClient((request) async {
            expect(request.url.path, path);
            pages++;
            expect(request.url.queryParameters, {
              ...expected,
              'page': '$pages',
            });
            return http.Response(
              jsonEncode({
                'packages': [
                  if (latest) _package('example') else {'package': 'example'},
                ],
                if (pages == 1)
                  'next': Uri.https('pub.dev', path, {
                    ...expected,
                    'page': '2',
                  }).toString(),
              }),
              200,
            );
          });
          addTearDown(client.close);
          final service = PackageService(client);
          final first = await service.fetchPackages(
            searchQuery: text,
            category: mode.key,
          ) as PackageListPage;
          expect(first.packages.single.name, 'example');
          expect(first.packages.single.latestVersion, latest ? '1.2.3' : null);
          expect(
            first.packages.single.publishedAt,
            latest ? DateTime.utc(2025, 2, 3) : null,
          );
          expect(first.packages.single.isDiscontinued, latest);
          expect(first.continuation, isNotNull);
          final second = await service.fetchPackages(
            searchQuery: text,
            category: mode.key,
            continuation: first.continuation,
          ) as PackageListPage;
          expect(second.continuation, isNull);
          expect(pages, 2);
        },
      );
    }
  }

  test(
    'rejects unsafe or mismatched category continuations before requesting',
    () async {
      final client = MockClient((_) async => throw StateError('must not send'));
      addTearDown(client.close);
      final service = PackageService(client);
      for (final value in [
        'http://pub.dev/api/search?sort=trending&page=2',
        'https://other.test/api/search?sort=trending&page=2',
        'https://pub.dev/api/packages?sort=trending&page=2',
        'https://pub.dev/api/search?sort=updated&page=2',
        'https://pub.dev/api/search?page=2',
        'https://pub.dev/api/search?sort=trending&sort=updated&page=2',
        'https://pub.dev/api/search?sort=trending&page=2&page=3',
        'https://pub.dev/api/search?sort=trending&page=0',
        'https://pub.dev/api/search?sort=trending&page=2&q=other',
        'https://pub.dev/api/search?sort=trending&page=2#fragment',
      ]) {
        expect(
          await service.fetchPackages(
            searchQuery: '',
            category: PackageCategory.trending,
            continuation: Uri.parse(value),
          ),
          isA<PackageListFailure>(),
        );
      }
    },
  );

  testWidgets('a stalled list times out, aborts and stays retryable', (
    tester,
  ) async {
    var aborted = false;
    var requests = 0;
    final client = MockClient.streaming((request, _) async {
      if (++requests > 1) {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"packages":[]}')),
          200,
        );
      }
      final response = StreamController<List<int>>();
      unawaited(
        (request as http.AbortableRequest).abortTrigger!.then((_) {
          aborted = true;
          return response.close();
        }),
      );
      return http.StreamedResponse(response.stream, 200);
    });
    addTearDown(client.close);
    final service = PackageService(client);
    final pending = service.fetchPackages(searchQuery: '');
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(await pending, isA<PackageListFailure>());
    expect(aborted, isTrue);
    expect(
      await service.fetchPackages(searchQuery: ''),
      isA<PackageListPage>(),
    );
  });

  test('normalizes whitespace and keeps category predicate last', () async {
    final client = MockClient((request) async {
      expect(
        request.url.queryParameters['q'],
        '-is:flutter-favorite http client is:flutter-favorite',
      );
      return http.Response('{"packages":[]}', 200);
    });
    addTearDown(client.close);
    await PackageService(client).fetchPackages(
      searchQuery: '  -is:flutter-favorite  http\nclient ',
      category: PackageCategory.flutterFavorites,
    );
  });

  test('list loading and refresh never prefetch package details', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      return http.Response(
        jsonEncode({
          'packages': [
            for (var i = 0; i < 8; i++) {'package': 'pkg$i'},
            {'package': 'pkg0'},
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);
    final service = PackageService(client);
    for (final refresh in [false, false, true]) {
      final page = await service.fetchPackages(
        searchQuery: 'pkg',
        refreshMetadata: refresh,
      ) as PackageListPage;
      expect(page.packages, hasLength(8));
      expect(page.packages.every((p) => p.latestVersion == null), isTrue);
    }
    expect(requests.map((url) => url.path), ['/api/search', '/api/search']);
  });

  test('search discards continuations for another host or query', () async {
    final continuations = [
      'https://example.org/api/search?q=pkg&page=2',
      'https://pub.dev/api/search?q=other&page=2',
      'https://pub.dev/api/search?q=pkg&page=1',
    ];
    final client = MockClient((request) async {
      if (request.url.path == '/api/search') {
        return http.Response(
          jsonEncode({
            'packages': [
              {'package': 'pkg'},
            ],
            'next': continuations.removeAt(0),
          }),
          200,
        );
      }
      return http.Response(jsonEncode(_package('pkg')), 200);
    });
    addTearDown(client.close);
    final service = PackageService(client);
    for (var index = 0; index < 3; index++) {
      final page = await service.fetchPackages(
        searchQuery: 'pkg',
        refreshMetadata: true,
      ) as PackageListPage;
      expect(page.continuation, isNull);
    }
  });

  test(
    'browse decodes package metadata and recognizes the next page',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/packages');
        expect(request.url.queryParameters, {'page': '2'});
        return http.Response(
          jsonEncode({
            'packages': [_package('example')],
            'next_url': 'https://pub.dev/api/packages?page=3',
          }),
          200,
        );
      });
      addTearDown(client.close);

      final result = await PackageService(client).fetchPackages(
        searchQuery: '',
        continuation: Uri.parse('https://pub.dev/api/packages?page=2'),
      );
      final page = result as PackageListPage;
      expect(page.packages.single.latestVersion, '1.2.3');
      expect(page.packages.single.description, 'Description');
      expect(page.continuation, isNotNull);
    },
  );

  test(
    'search encodes query and retains server order without follow-up requests',
    () async {
      final requested = <Uri>[];
      final client = MockClient((request) async {
        final url = request.url;
        requested.add(url);
        if (url.path == '/api/search') {
          return http.Response(
            jsonEncode({
              'results': [
                {'package': 'a/b'},
                {'package': 'missing'},
                {'package': 'normal'},
              ],
              'next': Uri.https('pub.dev', '/api/search', {
                'q': 'a&b + c',
                'page': '2',
              }).toString(),
            }),
            200,
          );
        }
        final package = url.pathSegments.last;
        if (package == 'missing') return http.Response('', 404);
        return http.Response(jsonEncode(_package(package)), 200);
      });
      addTearDown(client.close);

      final result = await PackageService(client)
          .fetchPackages(searchQuery: 'a&b + c');
      final page = result as PackageListPage;
      expect(requested.first.queryParameters, {'q': 'a&b + c', 'page': '1'});
      expect(requested, hasLength(1));
      expect(page.packages.map((package) => package.name), [
        'a/b',
        'missing',
        'normal',
      ]);
      expect(page.packages.last.publishedAt, isNull);
      expect(page.continuation, isNotNull);
    },
  );
}

Map<String, Object> _package(String name) => {
  'name': name,
  'isDiscontinued': true,
  'latest': {
    'version': '1.2.3',
    'published': name == 'normal' ? 123 : '2025-02-03T00:00:00Z',
    'pubspec': {'description': 'Description'},
  },
};
