import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/home/data/package_model.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

class PackageService implements PackageRepository {
  PackageService(this._client, {this._logger});

  static const _metadataConcurrency = 3;
  static const _metadataCacheSize = 200;
  static const _metadataLifetime = Duration(minutes: 5);
  static const _requestTimeout = Duration(seconds: 10);

  final http.Client _client;
  final AppLogger? _logger;
  final _cache = <String, ({PackageInfo package, DateTime expires})>{};
  final _metadataWaiters = Queue<Completer<void>>();
  int _activeMetadataRequests = 0;

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    PackageCategory? category = PackageCategory.latest,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) async {
    final isSearch = searchQuery.trim().isNotEmpty;
    final event = switch ((isSearch, continuation != null)) {
      (true, true) => LogEvent.searchNextPage,
      (true, false) => LogEvent.search,
      (false, true) => LogEvent.browseNextPage,
      (false, false) => LogEvent.browse,
    };
    _logger?.record(event, LogOutcome.started);
    const path = '/api/search';
    final filter = switch (category) {
      PackageCategory.flutterFavorites => 'is:flutter-favorite',
      PackageCategory.topFlutter => 'sdk:flutter',
      PackageCategory.topDart => 'sdk:dart',
      _ => '',
    };
    // pub.dev resolves repeated predicates in order. Keep the category last
    // so a typed negation cannot disable it, and match canonical next URLs.
    final text = searchQuery.trim().replaceAll(RegExp(r'\s+'), ' ');
    final query = [text, filter].where((part) => part.isNotEmpty).join(' ');
    final sort = switch (category) {
      PackageCategory.trending => 'trending',
      PackageCategory.latest when !isSearch => 'updated',
      _ => null,
    };
    final parameters = <String, String>{
      if (query.isNotEmpty) 'q': query,
      'sort': ?sort,
    };
    final url = continuation == null
        ? Uri.https('pub.dev', path, {...parameters, 'page': '1'})
        : _continuation(continuation.toString(), parameters);

    if (url == null) {
      _logger?.record(
        event,
        LogOutcome.failed,
        failure: LogFailure.invalidInput,
      );
      return const PackageListFailure('Invalid package page.');
    }

    try {
      final response = await _get(url, cancellation, PubDevEndpoint.search);
      if (response.statusCode != 200) {
        _logger?.record(
          event,
          LogOutcome.failed,
          failure: LogFailure.http,
          httpStatus: response.statusCode,
        );
        return PackageListFailure(
          'Failed to load packages. Status code: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final entries = (data['packages'] ?? data['results'] ?? []) as List;
      final packageJson = entries.cast<Map<String, dynamic>>();
      final next = _continuation(
        data['next_url'] ?? data['nextUrl'] ?? data['next'],
        parameters,
      );
      final packages = await _fetchSearchDetails(
        packageJson,
        cancellation,
        refreshMetadata,
      );

      if (packageJson.isNotEmpty &&
          packages.isEmpty &&
          !(cancellation?.isCancelled ?? false)) {
        _logger?.record(
          event,
          LogOutcome.failed,
          failure: LogFailure.unavailable,
        );
        return const PackageListFailure('Could not load package metadata.');
      }
      _logger?.record(
        event,
        (cancellation?.isCancelled ?? false)
            ? LogOutcome.cancelled
            : LogOutcome.succeeded,
      );
      return PackageListPage(
        packages: packages,
        continuation: packageJson.isEmpty || next == url ? null : next,
      );
    } on http.RequestAbortedException {
      _logger?.record(event, LogOutcome.cancelled);
      return const PackageListFailure('Package request cancelled.');
    } on FormatException {
      _logger?.record(event, LogOutcome.failed, failure: LogFailure.response);
      return const PackageListFailure('Unexpected package data.');
    } on Exception {
      _logger?.record(event, LogOutcome.failed, failure: LogFailure.network);
      return const PackageListFailure(
        'An error occurred while loading packages.',
      );
    } on TypeError {
      _logger?.record(event, LogOutcome.failed, failure: LogFailure.response);
      return const PackageListFailure('Unexpected package data.');
    }
  }

  Uri? _continuation(Object? value, Map<String, String> parameters) {
    if (value is! String) return null;
    final url = Uri.tryParse(value);
    if (url == null ||
        url.scheme != 'https' ||
        url.host != 'pub.dev' ||
        url.port != 443 ||
        url.userInfo.isNotEmpty ||
        url.hasFragment ||
        url.path != '/api/search') {
      return null;
    }
    final actual = url.queryParametersAll;
    if (actual.keys.any((key) => !{'q', 'sort', 'page'}.contains(key)) ||
        actual.values.any((values) => values.length != 1)) {
      return null;
    }
    final page = int.tryParse(actual['page']?.single ?? '');
    if (page == null || page < 1) return null;
    for (final key in ['q', 'sort']) {
      if (actual[key]?.single != parameters[key]) return null;
    }
    return Uri.https('pub.dev', '/api/search', {
      ...parameters,
      'page': '$page',
    });
  }

  Future<http.Response> _get(
    Uri url,
    PackageRequestCancellation? cancellation,
    PubDevEndpoint endpoint,
  ) async {
    if (cancellation?.isCancelled ?? false) {
      throw http.RequestAbortedException(url);
    }
    final timeoutAbort = Completer<void>();
    final request = http.AbortableRequest(
      'GET',
      url,
      abortTrigger: Future.any([
        timeoutAbort.future,
        if (cancellation != null) cancellation.whenCancelled,
      ]),
    )..followRedirects = false;
    Future<http.Response> send() => _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(
          _requestTimeout,
          onTimeout: () {
            timeoutAbort.complete();
            throw TimeoutException(
              'Package request timed out',
              _requestTimeout,
            );
          },
        );
    return _logger?.trackGet(endpoint, send) ?? send();
  }

  Future<List<PackageInfo>> _fetchSearchDetails(
    List<Map<String, dynamic>> entries,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata,
  ) async {
    final names = entries
        .map((entry) => entry['package'])
        .whereType<String>()
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    final results = List<PackageInfo?>.filled(names.length, null);
    var next = 0;

    Future<void> work() async {
      while (next < names.length && !(cancellation?.isCancelled ?? false)) {
        final index = next++;
        results[index] = await _fetchMetadata(
          names[index],
          cancellation,
          refreshMetadata,
        );
      }
    }

    await Future.wait(List.generate(_metadataConcurrency, (_) => work()));
    final packages = results.whereType<PackageInfo>().toList();
    if (packages.length < names.length &&
        !(cancellation?.isCancelled ?? false)) {
      _logger?.record(
        LogEvent.searchMetadata,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
    }
    return packages;
  }

  Future<PackageInfo?> _fetchMetadata(
    String name,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata,
  ) async {
    final cached = _cache[name];
    if (!refreshMetadata &&
        cached != null &&
        cached.expires.isAfter(DateTime.now())) {
      return cached.package;
    }

    await _acquireMetadataSlot();
    try {
      final url = Uri(
        scheme: 'https',
        host: 'pub.dev',
        pathSegments: ['api', 'packages', name],
      );
      final response = await _get(url, cancellation, PubDevEndpoint.package);
      if (response.statusCode != 200 || (cancellation?.isCancelled ?? false)) {
        return null;
      }
      final package = parsePackageInfo(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
      _cache.remove(name);
      _cache[name] = (
        package: package,
        expires: DateTime.now().add(_metadataLifetime),
      );
      if (_cache.length > _metadataCacheSize) _cache.remove(_cache.keys.first);
      return package;
    } on Exception {
      return null;
    } on TypeError {
      return null;
    } finally {
      _releaseMetadataSlot();
    }
  }

  Future<void> _acquireMetadataSlot() {
    if (_activeMetadataRequests < _metadataConcurrency) {
      _activeMetadataRequests++;
      return Future.value();
    }
    final waiter = Completer<void>();
    _metadataWaiters.add(waiter);
    return waiter.future;
  }

  void _releaseMetadataSlot() {
    if (_metadataWaiters.isEmpty) {
      _activeMetadataRequests--;
    } else {
      _metadataWaiters.removeFirst().complete();
    }
  }
}
