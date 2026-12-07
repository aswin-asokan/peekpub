import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';

typedef ThemeState = ({ThemeMode mode, bool saving});

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._preferences, this._logger)
    : super((mode: _readMode(_preferences), saving: false));

  static const _darkModeKey = 'dark_mode';

  final SharedPreferences _preferences;
  final AppLogger _logger;

  static ThemeMode _readMode(SharedPreferences preferences) =>
      switch (preferences.getBool(_darkModeKey)) {
        true => ThemeMode.dark,
        false => ThemeMode.light,
        null => ThemeMode.system,
      };

  Future<bool> setDarkMode(bool enabled) async {
    final previous = state;
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    if (previous.saving || previous.mode == mode) return true;

    emit((mode: mode, saving: true));
    _logger.record(LogEvent.themeSave, LogOutcome.started);
    var saved = false;
    try {
      saved = await _preferences.setBool(_darkModeKey, enabled);
    } catch (_) {
      // The optimistic change is reverted if preference storage fails.
    }
    _logger.record(
      LogEvent.themeSave,
      saved ? LogOutcome.succeeded : LogOutcome.failed,
      failure: saved ? null : LogFailure.storage,
    );
    if (!isClosed) emit((mode: saved ? mode : previous.mode, saving: false));
    return saved;
  }
}
