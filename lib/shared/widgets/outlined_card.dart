import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class OutlinedCard extends StatelessWidget {
  const OutlinedCard({
    super.key,
    required this.borderColor,
    required this.children,
    this.onTap,
    this.spacing = AppStyles.smallGap,
    this.padding = const EdgeInsets.all(AppStyles.feedbackInset),
    this.alignment = CrossAxisAlignment.start,
    this.clipBehavior = Clip.antiAlias,
  });
  final Color borderColor;
  final List<Widget> children;
  final VoidCallback? onTap;
  final double spacing;
  final EdgeInsets padding;
  final CrossAxisAlignment alignment;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppStyles.cardRadius),
      side: BorderSide(color: borderColor),
    );
    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: alignment,
        spacing: spacing,
        children: children,
      ),
    );
    return Material(
      color: context.colorScheme.secondary,
      shape: shape,
      clipBehavior: clipBehavior,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, customBorder: shape, child: content),
    );
  }
}
