import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/update_status_colors.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';

class UpdateStatusBadge extends StatelessWidget {
  const UpdateStatusBadge({super.key, required this.hasUpdate});
  final bool hasUpdate;
  @override
  Widget build(BuildContext context) => MetadataBadge(
    hasUpdate
        ? context.loc.packageUpdateAvailable
        : context.loc.packageUpToDate,
    icon: hasUpdate ? Icons.arrow_upward : Icons.check,
    updateStatus: hasUpdate
        ? UpdateStatus.updateAvailable
        : UpdateStatus.upToDate,
  );
}

class PackageUpdateFooter extends StatelessWidget {
  const PackageUpdateFooter({
    super.key,
    required this.dateLabel,
    required this.showAction,
    required this.onMarkUpdated,
  });
  final String? dateLabel;
  final bool showAction;
  final VoidCallback? onMarkUpdated;
  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final loc = context.loc;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppStyles.smallGap,
        runSpacing: AppStyles.smallGap,
        children: [
          if (dateLabel != null)
            Text(
              dateLabel!,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.mutedTextColor,
              ),
            ),
          if (showAction)
            OutlinedButton.icon(
              onPressed: onMarkUpdated,
              style: OutlinedButton.styleFrom(
                foregroundColor: context.textTheme.bodySmall?.color,
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: .45),
                ),
                shape: AppStyles.buttonShape(AppStyles.buttonRadius),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppStyles.inputInset,
                  vertical: AppStyles.smallGap,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(
                Icons.check,
                size: AppStyles.compactActionIconSize,
              ),
              label: Text(loc.markPackageUpdated),
            ),
        ],
      ),
    );
  }
}
