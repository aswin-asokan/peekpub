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
    expect(details.githubLink, 'https://example.com/source');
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
  });

  test('detail service reports an unavailable package', () async {
    final client = MockClient((request) async => http.Response('', 404));
    addTearDown(client.close);

    expect(await PubDevService(client).fetchPackageInfo('missing'), isNull);
  });
}
