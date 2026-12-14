import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: context.colorScheme.secondary,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: builder,
);
