import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

extension AppThemeExt on BuildContext {
  AppLocalizations get loc => AppLocalizations.of(this)!;
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  Color get accentColor => colorScheme.brightness == Brightness.dark
      ? colorScheme.onPrimary
      : colorScheme.tertiary;
  Color get mutedTextColor => colorScheme.brightness == Brightness.dark
      ? colorScheme.onSecondary
      : colorScheme.onTertiary;

  /// Formats [date] in local `d/M/yy` format (for example, `4/12/26`).
  String formatShortDate(DateTime date) => DateFormat(
    'd/M/yy',
    Localizations.localeOf(this).toLanguageTag(),
  ).format(date.toLocal());
}
