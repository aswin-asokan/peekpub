import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

void main() {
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
              'next': 'https://pub.dev/api/search?page=2',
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
      expect(page.continuation, isNotNull);
    },
  );
}

Map<String, Object> _package(String name) => {
  'name': name,
  'latest': {
    'version': '1.2.3',
    'pubspec': {'description': 'Description'},
  },
};
