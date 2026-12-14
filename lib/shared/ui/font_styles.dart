import 'package:material_ui/material_ui.dart';

abstract final class FontStyles {
  static const family = 'Nunito Sans';

  static TextTheme textTheme(ColorScheme colors) => TextTheme(
    titleLarge: TextStyle(color: colors.onSurface, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(
      color: colors.onSurface,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(color: colors.onSurface, fontSize: 16),
    bodyLarge: TextStyle(color: colors.onSurface),
    bodyMedium: TextStyle(color: colors.onSurface, fontSize: 16),
    bodySmall: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
  );
}
