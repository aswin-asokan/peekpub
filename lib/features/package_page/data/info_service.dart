import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/package_page/data/info_model.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';

class PubDevService implements PackageDetailsRepository {
  const PubDevService(this._client, {this._logger});

  final http.Client _client;
  final AppLogger? _logger;

  @override
  Future<PackageDetails?> fetchPackageInfo(String packageName) async {
    _logger?.record(LogEvent.packageDetails, LogOutcome.started);
    final url = Uri(
      scheme: 'https',
      host: 'pub.dev',
      pathSegments: ['api', 'packages', packageName],
    );

    try {
      Future<http.Response> send() => _client.get(url);
      final response =
          await (_logger?.trackGet(PubDevEndpoint.package, send) ?? send());
      if (response.statusCode != 200) {
        _logger?.record(
          LogEvent.packageDetails,
          LogOutcome.failed,
          failure: LogFailure.http,
          httpStatus: response.statusCode,
        );
        return null;
      }

      final details = parsePackageDetails(
        packageName,
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      _logger?.record(LogEvent.packageDetails, LogOutcome.succeeded);
      return details;
    } on http.ClientException {
      _logger?.record(
        LogEvent.packageDetails,
        LogOutcome.failed,
        failure: LogFailure.network,
      );
      return null;
    } catch (_) {
      _logger?.record(
        LogEvent.packageDetails,
        LogOutcome.failed,
        failure: LogFailure.response,
      );
      return null;
    }
  }
}
