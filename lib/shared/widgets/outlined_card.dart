import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';

class OutlinedCard extends StatelessWidget {
  const OutlinedCard({
    super.key,
    required this.children,
    this.onTap,
    this.spacing = AppStyles.smallGap,
    this.padding = const EdgeInsets.all(AppStyles.feedbackInset),
    this.alignment = CrossAxisAlignment.start,
    this.clipBehavior = Clip.antiAlias,
  });

  final List<Widget> children;
  final VoidCallback? onTap;
  final double spacing;
  final EdgeInsets padding;
  final CrossAxisAlignment alignment;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final selected = SelectableRow.isSelected(context);
    final colors = context.colorScheme;
    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: alignment,
        spacing: spacing,
        children: children,
      ),
    );
    final interactive = onTap == null
        ? content
        : InkWell(onTap: onTap, child: content);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: clipBehavior,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.cardRadius),
              side: BorderSide(color: colors.primary, width: 1.5),
            )
          : null,
      child: interactive,
    );
  }
}
