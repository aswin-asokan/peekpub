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
    return GestureDetector(
      onTap: onTap,
      excludeFromSemantics: trailing != null,
      child: Row(
        spacing: AppStyles.rowGap,
        children: [
          HugeIcon(
            icon: icon,
            size: AppStyles.settingsIconSize,
            color: context.colorScheme.onTertiary,
          ),
          Expanded(child: Text(title, style: context.textTheme.titleSmall)),
          trailing ??
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                size: AppStyles.actionIconSize,
                color: context.colorScheme.onTertiary,
              ),
        ],
      ),
    );
  }
}
