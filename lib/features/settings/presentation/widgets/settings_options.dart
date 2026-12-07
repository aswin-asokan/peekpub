import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class SettingsOptions extends StatelessWidget {
  const SettingsOptions({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        spacing: AppStyles.rowGap,
        children: [
          Icon(
            icon,
            size: AppStyles.settingsIconSize,
            color: context.colorScheme.onTertiary,
          ),
          Expanded(child: Text(title, style: context.textTheme.titleSmall)),
          Icon(
            Icons.arrow_forward_ios,
            size: AppStyles.actionIconSize,
            color: context.colorScheme.onTertiary,
          ),
        ],
      ),
    );
  }
}
