import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';

class SharedPreferencesLocaleRepository implements LocaleRepository {
  const SharedPreferencesLocaleRepository(this._preferences);

  static const _languageCode = 'language_code';

  final SharedPreferences _preferences;

  @override
  AppLanguage read() =>
      AppLanguage.fromCode(_preferences.getString(_languageCode));

  @override
  Future<void> save(AppLanguage language) async {
    if (!await _preferences.setString(_languageCode, language.code)) {
      throw StateError('Unable to save the selected language.');
    }
  }
}
