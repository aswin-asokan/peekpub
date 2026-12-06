import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.name,
    required this.description,
    required this.version,
    required this.onPress,
  });
  final String name;
  final String description;
  final String version;
  final VoidCallback onPress;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPress,
      child: Padding(
        padding: const EdgeInsets.all(AppStyles.itemGap),
        child: CustomContainer(
          spacing: AppStyles.itemGap,
          children: [
            Text(name, style: context.textTheme.titleMedium),
            Text(description, style: context.textTheme.bodySmall),
            FittedBox(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppStyles.badgeInset,
                  horizontal: AppStyles.itemGap,
                ),

                decoration: BoxDecoration(
                  color: context.colorScheme.primary,
                  borderRadius: BorderRadius.circular(AppStyles.cardRadius),
                ),
                child: Center(
                  child: Text("v$version", style: context.textTheme.labelSmall),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
