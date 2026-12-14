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
    final palette = context.statusColors;
    final (statusLabel, pair) = switch (status) {
      PackageMaintenance.good => (loc.goodMaintenance, palette.good),
      PackageMaintenance.moderate => (
        loc.moderateMaintenance,
        palette.moderate,
      ),
      PackageMaintenance.low => (loc.lowMaintenance, palette.low),
      PackageMaintenance.discontinued => (
        loc.discontinued,
        (
          background: colors.errorContainer,
          foreground: colors.onErrorContainer,
        ),
      ),
    };
    final badge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppStyles.itemGap,
        vertical: AppStyles.badgeInset,
      ),
      decoration: ShapeDecoration(
        color: pair.background,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label ?? statusLabel,
        style: context.textTheme.bodySmall?.copyWith(color: pair.foreground),
      ),
    );
    return status == PackageMaintenance.discontinued
        ? badge
        : Tooltip(message: loc.maintenanceBasedOnRelease, child: badge);
  }
}
