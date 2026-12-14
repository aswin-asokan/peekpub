import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class EmptyStateMessage extends StatelessWidget {
  const EmptyStateMessage({
    super.key,
    required this.message,
    this.style,
    this.padding = const EdgeInsets.all(AppStyles.feedbackInset),
  });
  final String message;
  final TextStyle? style;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: padding,
      child: Text(message, style: style, textAlign: TextAlign.center),
    ),
  );
}
