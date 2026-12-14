import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';

typedef ThemeState = ({ThemeMode mode, bool useDynamicColor, bool saving});

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._preferences, this._logger)
    : super((
        mode: _readMode(_preferences),
        useDynamicColor: _preferences.getBool(_dynamicKey) ?? false,
        saving: false,
      ));

  static const _dynamicKey = 'dynamic_color';
  static const _darkModeKey = 'dark_mode';

  final SharedPreferences _preferences;
  final AppLogger _logger;

  static ThemeMode _readMode(SharedPreferences preferences) =>
      switch (preferences.getBool(_darkModeKey)) {
        true => ThemeMode.dark,
        false => ThemeMode.light,
        null => ThemeMode.system,
      };

  Future<bool> setDarkMode(bool enabled) => _save(
    _darkModeKey,
    enabled,
    mode: enabled ? ThemeMode.dark : ThemeMode.light,
  );

  Future<bool> setDynamicColor(bool enabled) =>
      _save(_dynamicKey, enabled, useDynamicColor: enabled);

  Future<bool> _save(
    String key,
    bool enabled, {
    ThemeMode? mode,
    bool? useDynamicColor,
  }) async {
    final previous = state;
    if (previous.saving) return false;
    final next = (
      mode: mode ?? previous.mode,
      useDynamicColor: useDynamicColor ?? previous.useDynamicColor,
      saving: false,
    );
    if (next == previous) return true;
    emit((
      mode: next.mode,
      useDynamicColor: next.useDynamicColor,
      saving: true,
    ));
    _logger.record(LogEvent.themeSave, LogOutcome.started);
    var saved = false;
    try {
      saved = await _preferences.setBool(key, enabled);
    } catch (_) {
      // The optimistic change is reverted if preference storage fails.
    }
    _logger.record(
      LogEvent.themeSave,
      saved ? LogOutcome.succeeded : LogOutcome.failed,
      failure: saved ? null : LogFailure.storage,
    );
    if (!isClosed) emit(saved ? next : previous);
    return saved;
  }
}
