import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class SettingsOptions extends StatelessWidget {
  const SettingsOptions({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });
  final List<List<dynamic>> icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      excludeFromSemantics: trailing != null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Row(
          spacing: AppStyles.rowGap,
          children: [
            HugeIcon(
              icon: icon,
              size: AppStyles.settingsIconSize,
              color: context.mutedTextColor,
            ),
            Expanded(child: Text(title, style: context.textTheme.titleSmall)),
            trailing ??
                HugeIcon(
                  icon: HugeIcons.strokeRoundedArrowRight01,
                  size: AppStyles.actionIconSize,
                  color: context.mutedTextColor,
                ),
          ],
        ),
      ),
    );
  }
}
