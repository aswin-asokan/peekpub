import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';

class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.name,
    required this.description,
    required this.version,
    required this.onPress,
    this.publishedAt,
    this.isDiscontinued = false,
    this.topPadding = AppStyles.itemGap,
  });
  final String name;
  final String description;
  final String version;
  final VoidCallback onPress;
  final DateTime? publishedAt;
  final bool isDiscontinued;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final publishedAt = this.publishedAt;
    final status = classifyPackageMaintenance(
      publishedAt: publishedAt,
      isDiscontinued: isDiscontinued,
      now: now,
    );
    return GestureDetector(
      onTap: onPress,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppStyles.itemGap,
          topPadding,
          AppStyles.itemGap,
          AppStyles.itemGap,
        ),
        child: CustomContainer(
          spacing: AppStyles.itemGap,
          children: [
            Text(name, style: context.textTheme.titleMedium),
            Text(description, style: context.textTheme.bodySmall),
            Wrap(
              spacing: AppStyles.itemGap,
              runSpacing: AppStyles.tightGap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppStyles.badgeInset,
                    horizontal: AppStyles.itemGap,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primary,
                    borderRadius: BorderRadius.circular(AppStyles.cardRadius),
                  ),
                  child: Text('v$version', style: context.textTheme.labelSmall),
                ),
                if (status != null) PackageMaintenanceBadge(status: status),
                if (publishedAt != null && !publishedAt.isAfter(now))
                  Text(
                    context.loc.updatedOnDate(publishedAt.toUtc()),
                    style: context.textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
