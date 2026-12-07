import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';

LogStore createLogStore() => _BrowserLogStore();

class _BrowserLogStore implements LogStore {
  static const _prefix = 'peekpub.log.';
  // Leave space for other site data within the browser's storage quota.
  static const _maxDailyCharacters = 256 * 1024;

  final _preferences = SharedPreferencesAsync();

  @override
  Future<List<String>> days() async => [
    for (final key in await _preferences.getKeys())
      if (key.startsWith(_prefix))
        if (key.substring(_prefix.length) case final day
            when logDayPattern.hasMatch(day))
          day,
  ];

  @override
  Future<void> append(String day, String line) async {
    var data = (await read(day)) + line;
    final overflow = data.length - _maxDailyCharacters;
    if (overflow > 0) {
      data = data.substring(data.indexOf('\n', overflow - 1) + 1);
    }
    await _preferences.setString('$_prefix$day', data);
  }

  @override
  Future<String> read(String day) async =>
      await _preferences.getString('$_prefix$day') ?? '';

  @override
  Future<void> delete(String day) => _preferences.remove('$_prefix$day');
}
