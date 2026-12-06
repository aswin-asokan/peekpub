import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/font_styles.dart';

final lightmode = ThemeData(
  colorScheme: _colors,
  scaffoldBackgroundColor: const Color(0xffffffff),
  textTheme: FontStyles.textTheme(_colors, dark: false),
);

const _colors = ColorScheme.light(
  primary: Color(0xff4886db),
  onPrimary: Color(0xffe6f9ff),
  secondary: Color(0xfff4f5f6),
  onSecondary: Color(0xfff4f5f6),
  tertiary: Color(0xff2a3c50),
  onTertiary: Color(0xff696c6e),
  surface: Color(0xff1c2834),
  onSurface: Color(0xffffffff),
  surfaceTint: Color(0xff1c2834),
);
