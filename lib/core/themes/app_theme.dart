import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/status_colors.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/font_styles.dart';

ThemeData buildAppTheme(Brightness brightness, ColorScheme? dynamicScheme) {
  final colors =
      dynamicScheme ??
      ColorScheme.fromSeed(
        seedColor: const Color(0xff4886db),
        brightness: brightness,
        surface: brightness == Brightness.dark
            ? const Color(0xff131316)
            : Colors.white,
      );
  return ThemeData(
    fontFamily: FontStyles.family,
    colorScheme: colors,
    textTheme: FontStyles.textTheme(colors),
    extensions: [StatusColors.forBrightness(brightness)],
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarThemeData(
      centerTitle: true,
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.cardRadius),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.inverseSurface,
      contentTextStyle: TextStyle(
        color: colors.onInverseSurface,
        fontFamily: FontStyles.family,
      ),
    ),
  );
}
