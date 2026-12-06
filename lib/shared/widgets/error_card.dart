import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class ErrorCard extends StatelessWidget {
  const ErrorCard({
    super.key,
    required this.error,
    required this.onPress,
    this.label = 'Retry',
  });
  final VoidCallback onPress;
  final String error;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: context.colorScheme.primary,
            size: 48,
          ),
          const SizedBox(height: 10),
          Text(
            error,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPress,
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  context.colorScheme.primary,
                ),
              ),
              child: Text(label, style: context.textTheme.labelSmall),
            ),
          ),
        ],
      ),
    );
  }
}
