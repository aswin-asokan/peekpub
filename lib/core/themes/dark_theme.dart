import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/app_theme.dart';

final darkmode = buildDarkTheme();

ThemeData buildDarkTheme({ColorScheme? dynamicScheme}) =>
    buildAppTheme(Brightness.dark, dynamicScheme);
