import 'package:material_ui/material_ui.dart';

class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.onPress,
    this.primary = false,
    required this.title,
  });
  final bool primary;
  final String title;
  final VoidCallback? onPress;
  @override
  Widget build(BuildContext context) {
    final label = Text(title, textAlign: TextAlign.center);
    return primary
        ? FilledButton(onPressed: onPress, child: label)
        : FilledButton.tonal(onPressed: onPress, child: label);
  }
}
