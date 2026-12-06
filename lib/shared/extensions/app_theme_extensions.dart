import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

extension AppThemeExt on BuildContext {
  AppLocalizations get loc => AppLocalizations.of(this)!;
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
}
