import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

extension ProjectControls on BuildContext {
  Color get projectOptionColor => colorScheme.surfaceContainerHighest;
  TextStyle? get projectSheetTitle => textTheme.headlineSmall?.copyWith(
    color: textTheme.bodySmall?.color,
    fontWeight: FontWeight.w700,
  );
}
