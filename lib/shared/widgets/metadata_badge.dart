import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/update_status_colors.dart';

class MetadataBadge extends StatelessWidget {
  const MetadataBadge(
    this.label, {
    super.key,
    this.icon,
    this.maxLines,
    this.updateStatus,
  });

  final String label;
  final IconData? icon;
  final int? maxLines;
  final UpdateStatus? updateStatus;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final palette = updateStatus?.colorsFor(context.statusColors);
    final background = palette?.background ?? colors.secondaryContainer;
    final style = context.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w500,
      color: palette?.foreground ?? colors.onSecondaryContainer,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppStyles.badgeInset,
        horizontal: AppStyles.itemGap,
      ),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: background,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppStyles.tightGap,
        children: [
          if (icon != null) Icon(icon, color: style?.color, size: 16),
          Flexible(
            child: Text(
              label,
              style: style,
              maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
