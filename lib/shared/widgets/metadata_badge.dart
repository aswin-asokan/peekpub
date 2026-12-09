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
    final palette = updateStatus?.colorsFor(colors);
    final background =
        palette?.background ??
        Color.alphaBlend(
          colors.primary.withValues(alpha: icon == null ? .16 : .32),
          colors.secondary,
        );
    final style = context.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w500,
      color: palette?.foreground,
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
