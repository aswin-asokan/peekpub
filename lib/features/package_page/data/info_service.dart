import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/package_page/data/info_model.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';

enum PackageReleaseStatus { found, missing, retry, malformed }

typedef PackageReleaseResult = ({
  PackageReleaseStatus status,
  String? version,
  DateTime? retryAt,
});

typedef ProjectReleaseResult = ({
  PackageReleaseResult release,
  DateTime? publishedAt,
  bool? discontinued,
});

class PubDevService implements PackageDetailsRepository {
  const PubDevService(this._client, {this._logger});

  final http.Client _client;
  final AppLogger? _logger;

  @override
  Future<PackageDetails?> fetchPackageInfo(String packageName) async {
    _logger?.record(LogEvent.packageDetails, LogOutcome.started);
    try {
      final response = await _getPackage(packageName);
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

  Future<PackageReleaseResult> fetchStableRelease(String packageName) async =>
      (await fetchProjectRelease(packageName)).release;

  Future<ProjectReleaseResult> fetchProjectRelease(String packageName) async {
    try {
      final response = await _getPackage(
        packageName,
        timeout: const Duration(seconds: 7),
      );
      if (response.statusCode == 404) {
        return _projectResult(PackageReleaseStatus.missing);
      }
      if (response.statusCode != 200) {
        final now = DateTime.now().toUtc();
        final retryAt =
            _retryAt(response.headers['retry-after'], now) ??
            (response.statusCode == 429
                ? now.add(const Duration(minutes: 15))
                : null);
        return _projectResult(PackageReleaseStatus.retry, retryAt: retryAt);
      }

      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) throw const FormatException();
      final version = parseLatestStableRelease(json);
      return _projectResult(
        PackageReleaseStatus.found,
        version: version,
        publishedAt: stableReleasePublication(json, version),
        discontinued: switch (json['isDiscontinued']) {
          null => false,
          final bool value => value,
          _ => null,
        },
      );
    } on FormatException {
      return _projectResult(PackageReleaseStatus.malformed);
    } on http.ClientException {
      return _projectResult(PackageReleaseStatus.retry);
    } on TimeoutException {
      return _projectResult(PackageReleaseStatus.retry);
    }
  }

  ProjectReleaseResult _projectResult(
    PackageReleaseStatus status, {
    String? version,
    DateTime? retryAt,
    DateTime? publishedAt,
    bool? discontinued,
  }) => (
    release: (status: status, version: version, retryAt: retryAt),
    publishedAt: publishedAt,
    discontinued: discontinued,
  );

  Future<http.Response> _getPackage(String packageName, {Duration? timeout}) {
    final url = Uri(
      scheme: 'https',
      host: 'pub.dev',
      pathSegments: ['api', 'packages', packageName],
    );

    Future<http.Response> send() async {
      if (timeout == null) return _client.get(url);
      final abort = Completer<void>();
      final request = http.AbortableRequest(
        'GET',
        url,
        abortTrigger: abort.future,
      );
      final response = _client.send(request).then(http.Response.fromStream);
      return response.timeout(
        timeout,
        onTimeout: () {
          abort.complete();
          throw TimeoutException('Package release request timed out', timeout);
        },
      );
    }

    return _logger?.trackGet(PubDevEndpoint.package, send) ?? send();
  }
}

DateTime? _retryAt(String? header, DateTime now) {
  if (header == null) return null;
  final seconds = int.tryParse(header);
  if (seconds != null && seconds >= 0 && seconds <= 2147483647) {
    return now.add(Duration(seconds: seconds));
  }
  try {
    return DateFormat(
      "EEE, dd MMM yyyy HH:mm:ss 'GMT'",
      'en',
    ).parseStrict(header, true);
  } on FormatException {
    return null;
  }
}
