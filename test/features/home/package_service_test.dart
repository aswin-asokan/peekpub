import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

void main() {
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

      final result = await PackageService(client)
          .fetchPackages(searchQuery: '', page: 2);
      final page = result as PackageListPage;
      expect(page.packages.single.latestVersion, '1.2.3');
      expect(page.packages.single.description, 'Description');
      expect(page.hasMore, isTrue);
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
          .fetchPackages(searchQuery: 'a&b + c', page: 1);
      final page = result as PackageListPage;
      expect(requested.first.queryParameters, {'q': 'a&b + c', 'page': '1'});
      expect(requested[1].toString(), endsWith('/api/packages/a%2Fb'));
      expect(page.packages.map((package) => package.name), ['a/b', 'normal']);
      expect(page.hasMore, isTrue);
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
