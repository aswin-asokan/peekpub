import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

abstract final class SearchToolbarStyle {
  static const height = 56.0;
  static const radius = BorderRadius.all(Radius.circular(height / 2));

  static Color background(BuildContext context) =>
      context.colorScheme.surfaceContainerHigh;
  static Color foreground(BuildContext context) =>
      context.colorScheme.onSurface;
}
