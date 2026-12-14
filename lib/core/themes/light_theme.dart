import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/app_theme.dart';

final lightmode = buildLightTheme();

ThemeData buildLightTheme({ColorScheme? dynamicScheme}) =>
    buildAppTheme(Brightness.light, dynamicScheme);
