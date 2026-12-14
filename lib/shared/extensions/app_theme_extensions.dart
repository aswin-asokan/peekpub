import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/status_colors.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

extension AppThemeExt on BuildContext {
  AppLocalizations get loc => AppLocalizations.of(this)!;
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  Color get accentColor => colorScheme.primary;
  Color get mutedTextColor => colorScheme.onSurfaceVariant;
  StatusColors get statusColors =>
      Theme.of(this).extension<StatusColors>() ??
      StatusColors.forBrightness(colorScheme.brightness);

  /// Formats [date] in local `d/M/yy` format (for example, `4/12/26`).
  String formatShortDate(DateTime date) => DateFormat(
    'd/M/yy',
    Localizations.localeOf(this).toLanguageTag(),
  ).format(date.toLocal());
}
