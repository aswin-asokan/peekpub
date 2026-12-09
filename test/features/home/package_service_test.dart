import 'package:trelza_peekpub/features/home/domain/package_category.dart';

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

void main() {
  final modes = <PackageCategory?, Map<String, String>>{
    null: {},
    PackageCategory.latest: {'sort': 'updated'},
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
            if (mode.key == PackageCategory.latest) expected.remove('sort');
            expected['q'] = [text, expected['q']].whereType<String>().join(' ');
          }
          var pages = 0;
          var metadata = 0;
          final client = MockClient((request) async {
            if (request.url.path != '/api/search') {
              metadata++;
              return http.Response(jsonEncode(_package('example')), 200);
            }
            pages++;
            expect(request.url.queryParameters, {
              ...expected,
              'page': '$pages',
            });
            return http.Response(
              jsonEncode({
                'packages': [
                  {'package': 'example'},
                ],
                if (pages == 1)
                  'next': Uri.https('pub.dev', '/api/search', {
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
          expect(first.packages.single.latestVersion, '1.2.3');
          expect(first.packages.single.publishedAt, DateTime.utc(2025, 2, 3));
          expect(first.packages.single.isDiscontinued, isTrue);
          expect(first.continuation, isNotNull);
          final second = await service.fetchPackages(
            searchQuery: text,
            category: mode.key,
            continuation: first.continuation,
          ) as PackageListPage;
          expect(second.continuation, isNull);
          expect(metadata, 1);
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

  test(
    'failed metadata remains retryable rather than appearing empty',
    () async {
      var fail = true;
      final client = MockClient((request) async {
        if (request.url.path == '/api/search') {
          return http.Response('{"packages":[{"package":"example"}]}', 200);
        }
        return fail
            ? http.Response('', 503)
            : http.Response(jsonEncode(_package('example')), 200);
      });
      addTearDown(client.close);
      final service = PackageService(client);
      expect(
        await service.fetchPackages(searchQuery: ''),
        isA<PackageListFailure>(),
      );
      fail = false;
      expect(
        await service.fetchPackages(searchQuery: ''),
        isA<PackageListPage>(),
      );
    },
  );

  testWidgets('stalled Home metadata releases slots for Search', (
    tester,
  ) async {
    final stalled = <String>[];
    final aborted = <String>[];
    final client = MockClient.streaming((request, _) async {
      final url = request.url;
      final String body;
      if (url.path == '/api/search') {
        final names = url.queryParameters.containsKey('q')
            ? ['search_result']
            : ['stalled_one', 'stalled_two', 'stalled_three', 'home_result'];
        body = jsonEncode({
          'packages': [
            for (final name in names) {'package': name},
          ],
        });
      } else {
        final name = url.pathSegments.last;
        if (name.startsWith('stalled_')) {
          stalled.add(name);
          final response = StreamController<List<int>>();
          unawaited(
            (request as http.AbortableRequest).abortTrigger!.then((_) {
              aborted.add(name);
              return response.close();
            }),
          );
          return http.StreamedResponse(response.stream, 200);
        }
        body = jsonEncode(_package(name));
      }
      return http.StreamedResponse(Stream.value(utf8.encode(body)), 200);
    });
    addTearDown(client.close);
    final service = PackageService(client);
    final home = service.fetchPackages(searchQuery: '');
    await tester.pump();
    expect(stalled, hasLength(3));
    final search = service.fetchPackages(searchQuery: 'result');
    await tester.pump();
    expect(aborted, isEmpty);
    await tester.pump(const Duration(seconds: 10));
    expect(aborted, unorderedEquals(stalled));
    expect((await home as PackageListPage).packages.single.name, 'home_result');
    expect(
      (await search as PackageListPage).packages.single.name,
      'search_result',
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

  test('search limits concurrency and reuses recent metadata', () async {
    final started = Completer<void>();
    final release = Completer<void>();
    var active = 0;
    var maximum = 0;
    var metadataRequests = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/api/search') {
        return http.Response(
          jsonEncode({
            'packages': [
              for (var index = 0; index < 8; index++) {'package': 'pkg$index'},
              {'package': 'pkg0'},
            ],
          }),
          200,
        );
      }
      metadataRequests++;
      active++;
      if (active > maximum) maximum = active;
      if (active == 3 && !started.isCompleted) started.complete();
      await release.future;
      active--;
      return http.Response(
        jsonEncode(_package(request.url.pathSegments.last)),
        200,
      );
    });
    addTearDown(client.close);

    final service = PackageService(client);
    final pending = service.fetchPackages(searchQuery: 'packages');
    await started.future;
    expect(metadataRequests, 3);
    release.complete();
    final page = await pending as PackageListPage;
    expect(page.packages, hasLength(8));
    expect(maximum, 3);
    expect(page.continuation, isNull);

    await service.fetchPackages(searchQuery: 'other query');
    expect(metadataRequests, 8);
    await service.fetchPackages(
      searchQuery: 'other query',
      refreshMetadata: true,
    );
    expect(metadataRequests, 16);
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
      final page =
          await service.fetchPackages(searchQuery: 'pkg') as PackageListPage;
      expect(page.continuation, isNull);
    }
  });

  test(
    'browse decodes package metadata and recognizes the next page',
    () async {
      final client = MockClient((request) async {
        if (request.url.path != '/api/search') {
          return http.Response(jsonEncode(_package('example')), 200);
        }
        expect(request.url.path, '/api/search');
        expect(request.url.queryParameters, {'sort': 'updated', 'page': '2'});
        return http.Response(
          jsonEncode({
            'packages': [
              {'package': 'example'},
            ],
            'next_url': 'https://pub.dev/api/search?sort=updated&page=3',
          }),
          200,
        );
      });
      addTearDown(client.close);

      final result = await PackageService(client).fetchPackages(
        searchQuery: '',
        continuation: Uri.parse(
          'https://pub.dev/api/search?sort=updated&page=2',
        ),
      );
      final page = result as PackageListPage;
      expect(page.packages.single.latestVersion, '1.2.3');
      expect(page.packages.single.description, 'Description');
      expect(page.continuation, isNotNull);
    },
  );

  test(
    'search encodes query and path segments and enriches in result order',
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
      expect(requested[1].toString(), endsWith('/api/packages/a%2Fb'));
      expect(page.packages.map((package) => package.name), ['a/b', 'normal']);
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
