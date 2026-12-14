import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';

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
    final change = onChanged;

    return MergeSemantics(
      child: SettingsOptions(
        icon: icon,
        title: title,
        onTap: change == null ? null : () => change(!value),
        trailing: Switch(value: value, onChanged: change),
      ),
    );
  }
}
