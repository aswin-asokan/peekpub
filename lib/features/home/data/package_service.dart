import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/network/request_backoff.dart';
import 'package:trelza_peekpub/features/home/data/package_model.dart';
import 'package:trelza_peekpub/features/home/data/package_name_index.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

class PackageService implements PackageRepository {
  PackageService(
    this._client, {
    AppLogger? logger,
    SharedPreferences? preferences,
  }) : _logger = logger,
       _index = PackageNameIndex(preferences, logger);

  static const _pageLimit = 50;
  final _pages = <Uri, ({PackageListPage page, DateTime expires})>{};
  final _backoffs = <PubDevEndpoint, RequestBackoff>{};
  final PackageNameIndex _index;

  static const _requestTimeout = Duration(seconds: 10);

  final http.Client _client;
  final AppLogger? _logger;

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
    final endpoint = category == PackageCategory.latest && !isSearch
        ? PubDevEndpoint.packages
        : PubDevEndpoint.search;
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
      _ => null,
    };
    final parameters = <String, String>{
      if (query.isNotEmpty) 'q': query,
      'sort': ?sort,
    };
    final url = continuation == null
        ? Uri.https('pub.dev', endpoint.path, {...parameters, 'page': '1'})
        : _continuation(continuation.toString(), parameters, endpoint);

    if (url == null) {
      _logger?.record(
        event,
        LogOutcome.failed,
        failure: LogFailure.invalidInput,
      );
      return const PackageListFailure('Invalid package page.');
    }

    if (cancellation?.isCancelled ?? false) return _cancelled(event);
    if (refreshMetadata) {
      _pages.removeWhere(
        (key, _) =>
            key.path == endpoint.path &&
            key.queryParameters['q'] == parameters['q'] &&
            key.queryParameters['sort'] == parameters['sort'],
      );
    }
    final cached = _pages.remove(url);
    if (cached != null && cached.expires.isAfter(clock.now())) {
      _pages[url] = cached;
      _logger?.record(event, LogOutcome.succeeded);
      return cached.page;
    }

    // Never mix local matches into category rankings or later pages.
    final fallbackQuery =
        continuation == null &&
            filter.isEmpty &&
            sort == null &&
            RegExp(r'^[a-zA-Z0-9_ ]+$').hasMatch(text)
        ? text.replaceAll(' ', '_')
        : null;

    Future<PackageListResult> unavailable(LogFailure failure, [int? status]) =>
        _unavailable(event, fallbackQuery, cancellation, failure, status);

    final http.Response response;
    try {
      response = await _get(url, cancellation, endpoint);
    } on http.RequestAbortedException {
      return _cancelled(event);
    } on Exception {
      return unavailable(LogFailure.network);
    }
    if (response.statusCode != 200) {
      return unavailable(LogFailure.http, response.statusCode);
    }
    final packages = <String, PackageInfo>{};
    final Uri? next;
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final entries = (data['packages'] ?? data['results']) as List;
      for (final entry in entries.whereType<Map<String, dynamic>>()) {
        final name = entry['name'] ?? entry['package'];
        if (name is! String || name.isEmpty) continue;
        // Search returns names only. Latest includes summaries in the page.
        packages[name] = entry['latest'] is Map<String, dynamic>
            ? parsePackageInfo({...entry, 'name': name})
            : PackageInfo(name: name);
      }
      if (entries.isNotEmpty && packages.isEmpty) throw const FormatException();
      next = _continuation(
        data['next_url'] ?? data['nextUrl'] ?? data['next'],
        parameters,
        endpoint,
      );
    } on TypeError {
      return unavailable(LogFailure.response);
    } on FormatException {
      return unavailable(LogFailure.response);
    }

    if (cancellation?.isCancelled ?? false) return _cancelled(event);
    final page = PackageListPage(
      packages: packages.values,
      continuation: packages.isEmpty || next == url ? null : next,
    );
    _pages[url] = (
      page: page,
      expires: clock.now().add(const Duration(minutes: 5)),
    );
    if (_pages.length > _pageLimit) _pages.remove(_pages.keys.first);
    _logger?.record(event, LogOutcome.succeeded);
    return page;
  }

  PackageListFailure _cancelled(LogEvent event) {
    _logger?.record(event, LogOutcome.cancelled);
    return const PackageListFailure('Package request cancelled.');
  }

  Future<PackageListResult> _unavailable(
    LogEvent event,
    String? fallbackQuery,
    PackageRequestCancellation? cancellation,
    LogFailure failure,
    int? status,
  ) async {
    if (cancellation?.isCancelled ?? false) return _cancelled(event);
    _logger?.record(
      event,
      LogOutcome.failed,
      failure: failure,
      httpStatus: status,
    );
    if (fallbackQuery != null) {
      _logger?.record(LogEvent.searchFallback, LogOutcome.started);
      final names = await Future.any<List<String>>([
        _index.load(() async {
          final endpoint = PubDevEndpoint.packageNames;
          final response = await _get(
            Uri.https('pub.dev', endpoint.path),
            null,
            endpoint,
          );
          if (response.statusCode != 200) throw const FormatException();
          return response.body;
        }),
        if (cancellation != null)
          cancellation.whenCancelled.then((_) => <String>[]),
      ]);
      if (cancellation?.isCancelled ?? false) {
        return _cancelled(LogEvent.searchFallback);
      }
      final matches = PackageNameIndex.matches(
        fallbackQuery,
        names.followedBy(
          _pages.values.expand(
            (entry) => entry.page.packages.map((item) => item.name),
          ),
        ),
      );
      if (matches.isNotEmpty) {
        _logger?.record(LogEvent.searchFallback, LogOutcome.succeeded);
        return PackageListPage(
          packages: matches.map((name) => PackageInfo(name: name)),
          isFallback: true,
        );
      }
      _logger?.record(
        LogEvent.searchFallback,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
    }
    if (status == 429) {
      return const PackageListFailure(
        'Too many requests. Please try again later.',
      );
    }
    if (status != null) {
      return PackageListFailure(
        'Failed to load packages. Status code: $status',
      );
    }
    if (failure == LogFailure.response) {
      return const PackageListFailure('Unexpected package data.');
    }
    return const PackageListFailure(
      'An error occurred while loading packages.',
    );
  }

  Uri? _continuation(
    Object? value,
    Map<String, String> parameters,
    PubDevEndpoint endpoint,
  ) {
    if (value is! String) return null;
    final url = Uri.tryParse(value);
    if (url == null ||
        url.scheme != 'https' ||
        url.host != 'pub.dev' ||
        url.port != 443 ||
        url.userInfo.isNotEmpty ||
        url.hasFragment ||
        url.path != endpoint.path) {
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
    return Uri.https('pub.dev', endpoint.path, {
      ...parameters,
      'page': '$page',
    });
  }

  Future<http.Response> _get(
    Uri url,
    PackageRequestCancellation? cancellation,
    PubDevEndpoint endpoint,
  ) async {
    final backoff = _backoffs.putIfAbsent(endpoint, RequestBackoff.new);
    for (var attempt = 0; ; attempt++) {
      if (cancellation?.isCancelled ?? false) {
        throw http.RequestAbortedException(url);
      }
      if (backoff.active) return http.Response('', 429);
      final response = await _send(url, cancellation, endpoint);
      if (response.statusCode != 429) {
        if (response.statusCode == 200) backoff.succeeded();
        return response;
      }
      final delay = backoff.limited(response.headers['retry-after']);
      // Only retry a short wait once. Longer limits apply to subsequent
      // calls without keeping the user on a loading screen.
      if (endpoint == PubDevEndpoint.packageNames ||
          attempt > 0 ||
          delay > const Duration(seconds: 2)) {
        return response;
      }
      final ready = Completer<void>();
      final timer = Timer(delay, ready.complete);
      await Future.any<void>([
        ready.future,
        if (cancellation != null) cancellation.whenCancelled,
      ]);
      timer.cancel();
    }
  }

  Future<http.Response> _send(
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
}
