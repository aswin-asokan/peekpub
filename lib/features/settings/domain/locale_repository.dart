import 'package:trelza_peekpub/features/settings/domain/app_language.dart';

abstract interface class LocaleRepository {
  AppLanguage read();
  Future<void> save(AppLanguage language);
}
