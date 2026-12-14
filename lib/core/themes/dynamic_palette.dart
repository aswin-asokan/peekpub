import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';

/// Keeps platform availability separate from the user's saved preference.
class DynamicPalette extends InheritedWidget {
  const DynamicPalette({
    super.key,
    required this.light,
    required this.dark,
    required super.child,
  });

  final ColorScheme? light;
  final ColorScheme? dark;

  static DynamicPalette? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DynamicPalette>();

  bool get available => light != null && dark != null;

  ({ThemeData light, ThemeData dark}) themes(bool enabled) {
    if (!enabled || !available) return (light: lightmode, dark: darkmode);
    return (
      light: buildLightTheme(dynamicScheme: light),
      dark: buildDarkTheme(dynamicScheme: dark),
    );
  }

  @override
  bool updateShouldNotify(DynamicPalette oldWidget) =>
      light != oldWidget.light || dark != oldWidget.dark;
}
