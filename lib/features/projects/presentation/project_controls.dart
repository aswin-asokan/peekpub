import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

AppBar projectAppBar({
  required Widget title,
  Widget? leading,
  required List<Widget> actions,
}) => AppBar(
  centerTitle: false,
  titleSpacing: AppStyles.smallGap,
  toolbarHeight: AppStyles.searchToolbarHeight,
  leading: leading,
  title: title,
  actions: actions,
);

extension ProjectControls on BuildContext {
  Color get projectOptionColor => colorScheme.surfaceContainerHighest;
  TextStyle? get projectSheetTitle => textTheme.headlineSmall?.copyWith(
    color: textTheme.bodySmall?.color,
    fontWeight: FontWeight.w700,
  );
}
