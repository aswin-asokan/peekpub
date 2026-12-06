import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trelza_peekpub/features/home/data/package_model.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

class PackageService implements PackageRepository {
  const PackageService(this._client);

  final http.Client _client;

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    required int page,
  }) async {
    final isSearch = searchQuery.isNotEmpty;
    final url = Uri.https(
      'pub.dev',
      isSearch ? '/api/search' : '/api/packages',
      {if (isSearch) 'q': searchQuery, 'page': page.toString()},
    );

    try {
      final response = await _client.get(url);
      if (response.statusCode != 200) {
        return PackageListFailure(
          'Failed to load packages. Status code: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final entries = (data['packages'] ?? data['results'] ?? []) as List;
      final packageJson = entries.cast<Map<String, dynamic>>();
      final packages = isSearch
          ? await _fetchSearchDetails(packageJson)
          : packageJson.map(parsePackageInfo).toList();

      return PackageListPage(
        packages: packages,
        hasMore:
            (data['next_url'] != null || data['next'] != null) &&
            packages.isNotEmpty,
      );
    } catch (_) {
      return const PackageListFailure(
        'An error occurred while loading packages.',
      );
    }
  }

  Future<List<PackageInfo>> _fetchSearchDetails(
    List<Map<String, dynamic>> results,
  ) async {
    final responses = await Future.wait(
      results.map((entry) {
        final url = Uri(
          scheme: 'https',
          host: 'pub.dev',
          pathSegments: ['api', 'packages', entry['package'] as String],
        );
        return _client.get(url);
      }),
    );
    return [
      for (final response in responses)
        if (response.statusCode == 200)
          parsePackageInfo(jsonDecode(response.body) as Map<String, dynamic>),
    ];
  }
}
