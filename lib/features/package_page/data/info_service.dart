import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/network/request_backoff.dart';
import 'package:trelza_peekpub/features/package_page/data/info_model.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';

enum PackageReleaseStatus { found, missing, retry, malformed }

typedef PackageReleaseResult = ({
  PackageReleaseStatus status,
  String? version,
  DateTime? retryAt,
});

typedef PackageReleaseMetadata = ({
  PackageReleaseResult release,
  DateTime? publishedAt,
  bool? discontinued,
});

class PubDevService implements PackageDetailsRepository {
  PubDevService(this._client, {this._logger});

  final http.Client _client;
  final AppLogger? _logger;
  final _backoff = RequestBackoff();
  final _cache = <String, ({PackageDetails details, DateTime expires})>{};
  final _pending = <String, Future<PackageDetails?>>{};

  @override
  Future<PackageDetails?> fetchPackageInfo(
    String packageName, {
    bool refresh = false,
  }) {
    final cached = _cache[packageName];
    if (!refresh && cached != null && cached.expires.isAfter(clock.now())) {
      _cache.remove(packageName);
      _cache[packageName] = cached;
      return Future.value(cached.details);
    }
    if (_backoff.active) return Future.value(null);
    return _pending.putIfAbsent(
      packageName,
      () => _loadDetails(packageName).whenComplete(() {
        _pending.remove(packageName);
      }),
    );
  }

  Future<PackageDetails?> _loadDetails(String packageName) async {
    _logger?.record(LogEvent.packageDetails, LogOutcome.started);
    try {
      final response = await _getPackage(packageName);
      if (response.statusCode != 200) {
        if (response.statusCode == 429) {
          _backoff.limited(response.headers['retry-after']);
        }
        _logger?.record(
          LogEvent.packageDetails,
          LogOutcome.failed,
          failure: LogFailure.http,
          httpStatus: response.statusCode,
        );
        return null;
      }
      _backoff.succeeded();
      final now = clock.now().toUtc();
      final details = parsePackageDetails(
        packageName,
        jsonDecode(response.body) as Map<String, dynamic>,
        checkedAt: now,
      );
      _cache.remove(packageName);
      _cache[packageName] = (
        details: details,
        expires: now.add(const Duration(minutes: 5)),
      );
      if (_cache.length > 100) _cache.remove(_cache.keys.first);
      _logger?.record(LogEvent.packageDetails, LogOutcome.succeeded);
      return details;
    } catch (error) {
      _logger?.record(
        LogEvent.packageDetails,
        LogOutcome.failed,
        failure: error is http.ClientException || error is TimeoutException
            ? LogFailure.network
            : LogFailure.response,
      );
      return null;
    }
  }

  Future<PackageReleaseMetadata> fetchReleaseMetadata(
    String packageName,
  ) async {
    try {
      final response = await _getPackage(packageName);
      if (response.statusCode == 404) {
        return _releaseMetadata(PackageReleaseStatus.missing);
      }
      if (response.statusCode != 200) {
        final now = DateTime.now().toUtc();
        final retryAt =
            _retryAt(response.headers['retry-after'], now) ??
            (response.statusCode == 429
                ? now.add(const Duration(minutes: 15))
                : null);
        return _releaseMetadata(PackageReleaseStatus.retry, retryAt: retryAt);
      }

      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) throw const FormatException();
      final version = parseLatestStableRelease(json);
      return _releaseMetadata(
        PackageReleaseStatus.found,
        version: version,
        publishedAt: stableReleasePublication(json, version),
        discontinued: parsePackageDiscontinued(json),
      );
    } on FormatException {
      return _releaseMetadata(PackageReleaseStatus.malformed);
    } on http.ClientException {
      return _releaseMetadata(PackageReleaseStatus.retry);
    } on TimeoutException {
      return _releaseMetadata(PackageReleaseStatus.retry);
    }
  }

  PackageReleaseMetadata _releaseMetadata(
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

  Future<http.Response> _getPackage(String packageName) {
    final url = Uri(
      scheme: 'https',
      host: 'pub.dev',
      pathSegments: ['api', 'packages', packageName],
    );

    Future<http.Response> send() async {
      const timeout = Duration(seconds: 7);
      final abort = Completer<void>();
      final request = http.AbortableRequest(
        'GET',
        url,
        abortTrigger: abort.future,
      )..followRedirects = false;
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
