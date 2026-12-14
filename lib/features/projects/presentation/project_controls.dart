import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

AppBar projectAppBar(
  BuildContext context, {
  required Widget title,
  Widget? leading,
  required List<Widget> actions,
}) => AppBar(
  backgroundColor: context.colorScheme.secondary,
  centerTitle: false,
  titleSpacing: AppStyles.smallGap,
  toolbarHeight: AppStyles.searchToolbarHeight,
  scrolledUnderElevation: 0,
  leading: leading,
  title: title,
  actions: actions,
);

extension ProjectControls on BuildContext {
  Color get projectOptionColor => Color.alphaBlend(
    colorScheme.primary.withValues(alpha: .08),
    colorScheme.secondary,
  );
  TextStyle? get projectSheetTitle => textTheme.headlineSmall?.copyWith(
    color: textTheme.bodySmall?.color,
    fontWeight: FontWeight.w700,
  );

  BorderSide get projectCheckboxBorder =>
      BorderSide(color: accentColor, width: 2);
}

ButtonStyle projectActionStyle(
  BuildContext context, {
  bool tonal = false,
  Size? minimumSize,
}) {
  final colors = context.colorScheme;
  final dark = colors.brightness == Brightness.dark;
  return FilledButton.styleFrom(
    backgroundColor: dark && !tonal
        ? colors.primary
        : Color.alphaBlend(
            (dark ? colors.onPrimary : colors.primary).withValues(
              alpha: tonal ? .22 : .35,
            ),
            colors.secondary,
          ),
    foregroundColor: dark ? colors.onSurface : colors.tertiary,
    shape: const StadiumBorder(),
    minimumSize: minimumSize,
  );
}
