import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

abstract final class PackageSearchStyle {
  static const height = 56.0;
  static const radius = BorderRadius.all(Radius.circular(height / 2));

  static Color background(BuildContext context) {
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    return Color.alphaBlend(
      colors.tertiary.withValues(alpha: dark ? 0.65 : 0.12),
      Theme.of(context).scaffoldBackgroundColor,
    );
  }

  static Color foreground(BuildContext context) {
    final colors = context.colorScheme;
    return colors.brightness == Brightness.dark
        ? colors.onSurface
        : colors.tertiary;
  }
}
