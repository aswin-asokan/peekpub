import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trelza_peekpub/features/package_page/data/info_model.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';

class PubDevService implements PackageDetailsRepository {
  const PubDevService(this._client);

  final http.Client _client;

  @override
  Future<PackageDetails?> fetchPackageInfo(String packageName) async {
    final url = Uri(
      scheme: 'https',
      host: 'pub.dev',
      pathSegments: ['api', 'packages', packageName],
    );

    try {
      final response = await _client.get(url);
      if (response.statusCode != 200) return null;

      return parsePackageDetails(
        packageName,
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }
}
