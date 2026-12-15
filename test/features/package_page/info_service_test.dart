import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';

void main() {
  test('detail service encodes the name and decodes latest metadata', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://pub.dev/api/packages/a%2Fb');
      return http.Response(
        jsonEncode({
          'isDiscontinued': true,
          'latest': {
            'published': '2025-01-01',
            'pubspec': {
              'repository': 'https://example.com/source',
              'homepage': ' https://example.com/ ',
              'environment': {'sdk': '^3.14.2', 'flutter': '>=3.50.2'},
              'flutter': {
                'plugin': {
                  'platforms': {'android': {}, 'web': {}},
                },
              },
            },
          },
        }),
        200,
      );
    });
    addTearDown(client.close);

    final details = (await PubDevService(client).fetchPackageInfo('a/b'))!;
    expect(details.pubDevLink, 'https://pub.dev/packages/a%2Fb');
    expect(
      details.documentationLink,
      'https://pub.dev/documentation/a%2Fb/latest/',
    );
    expect(details.repositoryLink, 'https://example.com/source');
    expect(details.homepageLink, 'https://example.com/');
    expect(details.stableRelease, isNull);
    expect(details.publishedAt, DateTime.utc(2025));
    expect(details.isDiscontinued, isTrue);
    expect(details.sdkVersion, '^3.14.2');
    expect(details.flutterVersion, '>=3.50.2');
    expect(details.platforms, ['android', 'web']);
  });

  test('invalid publication metadata leaves other details available', () async {
    final client = MockClient((request) async {
      return http.Response(
        '{"latest":{"published":123,"version":"1.2.3"}}',
        200,
      );
    });
    addTearDown(client.close);

    final details = (await PubDevService(client).fetchPackageInfo('example'))!;
    expect(details.publishedAt, isNull);
    expect(details.version, '1.2.3');
    expect(details.stableRelease?.version, '1.2.3');
  });

  test('detail service reports an unavailable package', () async {
    final client = MockClient((request) async => http.Response('', 404));
    addTearDown(client.close);

    expect(await PubDevService(client).fetchPackageInfo('missing'), isNull);
  });

  test('stable release checks ignore prereleases and retractions', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/packages/example');
      return http.Response(
        jsonEncode({
          'isDiscontinued': true,
          'latest': {'version': '3.0.0-beta.1'},
          'versions': [
            {'version': '3.0.0-beta.1'},
            {'version': '2.0.0', 'retracted': true},
            {'version': '1.5.0+10', 'published': '2024-01-01'},
            {'version': '1.5.0+2'},
            {'version': 'invalid'},
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);

    final service = PubDevService(client);
    final details = (await service.fetchPackageInfo('example'))!;
    expect(details.version, '3.0.0-beta.1');
    expect(details.stableRelease?.version, '1.5.0+10');
    expect(details.stableRelease?.publishedAt, DateTime.utc(2024));
    expect(details.stableRelease?.discontinued, isTrue);

    final metadata = await service.fetchReleaseMetadata('example');
    expect(metadata.release.status, PackageReleaseStatus.found);
    expect(metadata.release.version, '1.5.0+10');
    expect(metadata.publishedAt, DateTime.utc(2024));
    expect(metadata.discontinued, isTrue);
  });

  test(
    'release checks distinguish throttling, missing and invalid responses',
    () async {
      final client = MockClient(
        (request) async => switch (request.url.pathSegments.last) {
          'missing' => http.Response('', 404),
          'throttled' => http.Response(
            '',
            429,
            headers: {'Retry-After': '120'},
          ),
          _ => http.Response('{"latest":{"version":"invalid"}}', 200),
        },
      );
      addTearDown(client.close);
      final service = PubDevService(client);
      expect(
        (await service.fetchReleaseMetadata('missing')).release.status,
        PackageReleaseStatus.missing,
      );
      expect(
        (await service.fetchReleaseMetadata('invalid')).release.status,
        PackageReleaseStatus.malformed,
      );
      final throttled = (await service.fetchReleaseMetadata('throttled'))
          .release;
      expect(throttled.status, PackageReleaseStatus.retry);
      expect(throttled.retryAt, isNotNull);
    },
  );
}
