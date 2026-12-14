import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';

class SettingsOptions extends StatelessWidget {
  const SettingsOptions({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
    this.showChevron = true,
  });
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showChevron;
  @override
  Widget build(BuildContext context) {
    final selected = SelectableRow.isSelected(context);
    final colors = context.colorScheme;
    final foreground = selected ? colors.primary : context.mutedTextColor;
    final radius = BorderRadius.circular(AppStyles.languageGap);
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.12)
          : Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        excludeFromSemantics: trailing != null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Padding(
            padding: selected
                ? const EdgeInsets.symmetric(horizontal: AppStyles.languageGap)
                : EdgeInsets.zero,
            child: Row(
              spacing: AppStyles.rowGap,
              children: [
                Icon(icon, size: AppStyles.settingsIconSize, color: foreground),
                Expanded(
                  child: Text(
                    title,
                    style: selected
                        ? context.textTheme.titleSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          )
                        : context.textTheme.titleSmall,
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (showChevron)
                  Icon(
                    Symbols.chevron_right_rounded,
                    size: AppStyles.actionIconSize,
                    color: foreground,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
