import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class SettingsToggle extends StatelessWidget {
  const SettingsToggle({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final List<List<dynamic>> icon;
  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final inactiveAccent = colors.brightness == Brightness.light
        ? colors.onTertiary
        : colors.onSecondary;
    final change = onChanged;

    return MergeSemantics(
      child: SettingsOptions(
        icon: icon,
        title: title,
        onTap: change == null ? null : () => change(!value),
        trailing: SizedBox(
          height: AppStyles.settingsIconSize,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Switch(
              value: value,
              onChanged: change,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
              inactiveThumbColor: inactiveAccent,
              inactiveTrackColor: Color.alphaBlend(
                inactiveAccent.withValues(alpha: 0.14),
                colors.secondary,
              ),
              trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected) ||
                    states.contains(WidgetState.disabled)) {
                  return null;
                }
                return inactiveAccent;
              }),
            ),
          ),
        ),
      ),
    );
  }
}
