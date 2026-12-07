import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/font_styles.dart';

final darkmode = ThemeData(
  fontFamily: FontStyles.family,
  colorScheme: _colors,
  scaffoldBackgroundColor: _background,
  appBarTheme: AppBarThemeData(
    centerTitle: true,
    backgroundColor: _background,
    foregroundColor: _colors.onSurface,
  ),
  textTheme: FontStyles.textTheme(_colors, dark: true),
);

const _background = Color(0xff131316);

const _colors = ColorScheme.dark(
  primary: Color(0xff154467),
  onPrimary: Color(0xff97a6b2),
  secondary: Color(0xff242b32),
  onSecondary: Color(0xffb9babc),
  tertiary: Color(0xff2a3c50),
  onTertiary: Color(0xff696c6e),
  surface: Color(0xff1c2834),
  onSurface: Color(0xffffffff),
  surfaceTint: Color(0xffffffff),
);
