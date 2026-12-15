import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';

/// Only public completion names are persisted. Queries stay in memory.
class PackageNameIndex {
  PackageNameIndex(this._preferences, this._logger);

  static const _key = 'pub_package_name_index';
  static const _lifetime = Duration(hours: 8);
  static final _validName = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');

  final SharedPreferences? _preferences;
  final AppLogger? _logger;
  List<String>? _names;
  DateTime? _expires;
  Future<List<String>>? _pending;

  Future<List<String>> load(Future<String> Function() download) {
    return _pending ??= _load(download).whenComplete(() => _pending = null);
  }

  Future<List<String>> _load(Future<String> Function() download) async {
    if (_names == null) {
      try {
        final stored = _preferences?.getString(_key);
        if (stored != null) {
          final data = jsonDecode(stored) as Map<String, dynamic>;
          _expires = DateTime.fromMillisecondsSinceEpoch(
            data['expires'] as int,
          );
          _names = _parse(data);
        }
      } catch (_) {
        _storageFailure();
      }
    }
    if (_names != null && _expires!.isAfter(clock.now())) return _names!;

    try {
      final data = jsonDecode(await download()) as Map<String, dynamic>;
      _names = _parse(data);
      _expires = clock.now().add(_lifetime);
    } catch (_) {
      // Keep an older index usable during an outage. Avoid hammering the
      // completion endpoint when the user keeps typing.
      _expires = clock.now().add(const Duration(minutes: 1));
      _names ??= const [];
      _logger?.record(
        LogEvent.searchFallback,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
      return _names!;
    }
    try {
      final saved = await _preferences?.setString(
        _key,
        jsonEncode({
          'expires': _expires!.millisecondsSinceEpoch,
          'packages': _names,
        }),
      );
      if (saved == false) _storageFailure();
    } catch (_) {
      _storageFailure();
    }
    return _names!;
  }

  List<String> _parse(Map<String, dynamic> data) {
    final names = (data['packages'] as List)
        .whereType<String>()
        .where(_validName.hasMatch)
        .toList();
    if (names.isEmpty) throw const FormatException();
    return names;
  }

  void _storageFailure() => _logger?.record(
    LogEvent.searchFallback,
    LogOutcome.failed,
    failure: LogFailure.storage,
  );

  static List<String> matches(String query, Iterable<String> names) {
    final needle = query.toLowerCase();
    final exact = <String>{};
    final prefix = <String>{};
    final other = <String>{};
    for (final name in names) {
      final lower = name.toLowerCase();
      if (lower == needle) {
        exact.add(name);
      } else if (lower.startsWith(needle)) {
        if (prefix.length < 10) prefix.add(name);
      } else if (other.length < 10 && lower.contains(needle)) {
        other.add(name);
      }
    }
    return {...exact, ...prefix, ...other}.take(10).toList();
  }
}
