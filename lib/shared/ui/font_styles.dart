import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

abstract final class FontStyles {
  static const emptySearchText = TextStyle(
    fontSize: 16,
    color: AppStyles.mutedFeedbackColor,
  );
  static const listEndText = TextStyle(color: AppStyles.mutedFeedbackColor);

  static TextTheme textTheme(ColorScheme colors, {required bool dark}) =>
      TextTheme(
        titleLarge: GoogleFonts.outfit(
          fontWeight: FontWeight.w300,
          fontSize: 26,
          color: colors.onSurface,
        ),
        titleMedium: GoogleFonts.outfit(
          fontWeight: FontWeight.w500,
          fontSize: 20,
          color: dark ? colors.onSurface : Colors.black,
        ),
        titleSmall: GoogleFonts.outfit(
          fontWeight: FontWeight.w500,
          fontSize: 18,
          color: colors.onTertiary,
        ),
        labelMedium: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: colors.onPrimary,
        ),
        labelSmall: GoogleFonts.outfit(
          fontWeight: FontWeight.w300,
          fontSize: 14,
          color: colors.onPrimary,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontWeight: dark ? FontWeight.w300 : FontWeight.bold,
          fontSize: 26,
          color: dark ? colors.onSurface : Colors.black,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontWeight: dark ? FontWeight.w400 : FontWeight.w500,
          fontSize: 16,
          color: colors.onTertiary,
        ),
        bodySmall: GoogleFonts.outfit(
          fontWeight: FontWeight.w300,
          fontSize: 14,
          color: dark ? colors.onSurface : Colors.black,
        ),
      );
}
