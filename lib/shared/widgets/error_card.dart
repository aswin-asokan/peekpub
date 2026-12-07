import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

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
      padding: const EdgeInsets.all(AppStyles.feedbackInset),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedAlert02,
            color: context.colorScheme.primary,
            size: AppStyles.feedbackIconSize,
          ),
          const SizedBox(height: AppStyles.itemGap),
          Text(
            error,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppStyles.sectionGap),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: double.infinity,
              minHeight: AppStyles.buttonMinHeight,
            ),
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
