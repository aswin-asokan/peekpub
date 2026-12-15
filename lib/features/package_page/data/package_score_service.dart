import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/network/request_backoff.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';

class PackageScoreService {
  PackageScoreService(this._client, {this._logger});

  final http.Client _client;
  final AppLogger? _logger;
  final _backoff = RequestBackoff();
  final _cache = <String, ({PackageScore score, DateTime expires})>{};
  final _pending = <String, Future<PackageScore?>>{};

  Future<PackageScore?> fetch(String name, {bool refresh = false}) {
    final cached = _cache[name];
    if (!refresh && cached != null && cached.expires.isAfter(clock.now())) {
      return Future.value(cached.score);
    }
    if (_backoff.active) return Future.value(null);
    return _pending.putIfAbsent(
      name,
      () => _fetch(name).whenComplete(() {
        _pending.remove(name);
      }),
    );
  }

  Future<PackageScore?> _fetch(String name) async {
    final url = Uri(
      scheme: 'https',
      host: 'pub.dev',
      pathSegments: ['api', 'packages', name, 'score'],
    );
    final abort = Completer<void>();
    Future<http.Response> send() {
      final request = http.AbortableRequest(
        'GET',
        url,
        abortTrigger: abort.future,
      )..followRedirects = false;
      return _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(
            const Duration(seconds: 7),
            onTimeout: () {
              abort.complete();
              throw TimeoutException('Package score request timed out');
            },
          );
    }

    try {
      final response =
          await (_logger?.trackGet(PubDevEndpoint.score, send) ?? send());
      if (response.statusCode == 429) {
        _backoff.limited(response.headers['retry-after']);
      }
      if (response.statusCode != 200) return null;
      _backoff.succeeded();
      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) return null;
      int? count(String key) => switch (data[key]) {
        int value when value >= 0 => value,
        _ => null,
      };
      final score = (
        downloads: count('downloadCount30Days'),
        likes: count('likeCount'),
        points: count('grantedPoints'),
        maxPoints: count('maxPoints'),
      );
      _cache.remove(name);
      _cache[name] = (
        score: score,
        expires: clock.now().add(const Duration(minutes: 2)),
      );
      if (_cache.length > 100) _cache.remove(_cache.keys.first);
      return score;
    } on Exception {
      return null;
    }
  }
}
