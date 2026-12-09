import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class PackageMaintenanceBadge extends StatelessWidget {
  const PackageMaintenanceBadge({super.key, required this.status, this.label});

  final PackageMaintenance status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final colors = context.colorScheme;
    final (statusLabel, background, foreground) = switch (status) {
      PackageMaintenance.good => (
        loc.goodMaintenance,
        AppStyles.positiveSurface,
        AppStyles.positiveText,
      ),
      PackageMaintenance.moderate => (
        loc.moderateMaintenance,
        const Color(0xffffefc9),
        const Color(0xff62430d),
      ),
      PackageMaintenance.low => (
        loc.lowMaintenance,
        const Color(0xfff9dfe1),
        const Color(0xff782b35),
      ),
      PackageMaintenance.discontinued => (
        loc.discontinued,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };
    final badge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyles.itemGap,
        vertical: AppStyles.badgeInset,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppStyles.smallRadius),
      ),
      child: Text(
        label ?? statusLabel,
        style: context.textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
    return status == PackageMaintenance.discontinued
        ? badge
        : Tooltip(message: loc.maintenanceBasedOnRelease, child: badge);
  }
}
