import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/update_status_colors.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';

class ProjectOverviewCard extends StatelessWidget {
  const ProjectOverviewCard({
    super.key,
    required this.draft,
    required this.releases,
    required this.onOpen,
  });

  final ProjectDraft draft;
  final Map<String, ProjectPackage> releases;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final accent = dark ? colors.onPrimary : colors.tertiary;
    final muted = dark ? colors.onSecondary : colors.onTertiary;
    final type = draft.members.any((member) => member.isFlutter)
        ? 'Flutter'
        : 'Dart';
    final source = !draft.importedFromPubspec
        ? loc.projectManual
        : draft.members.length == 1
        ? 'pubspec.yaml'
        : loc.projectPubspec;
    final packages = draft.publicPackages;
    final sdkVersions = draft.members
        .map((member) => member.dartVersion)
        .toSet();
    final sdk = sdkVersions.length == 1 ? sdkVersions.single : '';
    final (hasUpdates, allCurrent) = _releaseSummary(packages);
    var warningCount = 0;
    var hasDiscontinued = false;
    final now = DateTime.now();
    for (final name in packages) {
      final release = releases[name];
      final warning = packageMaintenanceWarning(
        publishedAt: release?.publishedAt,
        discontinued: release?.discontinued,
        now: now,
      );
      if (warning != null) {
        warningCount++;
        if (warning == PackageMaintenance.discontinued) {
          hasDiscontinued = true;
        }
      }
    }
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppStyles.cardRadius),
      side: BorderSide(color: accent.withValues(alpha: dark ? .30 : .22)),
    );

    return Material(
      color: colors.secondary,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        customBorder: shape,
        child: Padding(
          padding: AppStyles.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyles.rowGap,
            children: [
              Row(
                spacing: AppStyles.languageGap,
                children: [
                  Ink(
                    padding: const EdgeInsets.all(AppStyles.smallGap),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: .22),
                      borderRadius: BorderRadius.circular(
                        AppStyles.languageGap,
                      ),
                    ),
                    child: Icon(Icons.folder, color: accent),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(draft.name, style: context.textTheme.titleMedium),
                        Text(
                          '$source · $type',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: accent),
                ],
              ),
              Wrap(
                spacing: AppStyles.smallGap,
                runSpacing: AppStyles.smallGap,
                children: [
                  MetadataBadge(loc.projectPackageCount(packages.length)),
                  if (sdk.isNotEmpty) MetadataBadge('SDK $sdk'),
                  if (hasUpdates)
                    MetadataBadge(
                      loc.updatesAvailable,
                      icon: Icons.arrow_upward,
                      updateStatus: UpdateStatus.updateAvailable,
                    )
                  else if (allCurrent)
                    MetadataBadge(
                      loc.projectAllUpToDate,
                      icon: Icons.check,
                      updateStatus: UpdateStatus.upToDate,
                    ),
                  if (warningCount > 0)
                    PackageMaintenanceBadge(
                      status: hasDiscontinued
                          ? PackageMaintenance.discontinued
                          : PackageMaintenance.low,
                      label: loc.projectWarnings(warningCount),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  (bool, bool) _releaseSummary(Set<String> packages) {
    var hasUpdates = false;
    var allCurrent = packages.isNotEmpty;
    for (final member in draft.members) {
      for (final dependency in member.dependencies) {
        if (dependency.source != DependencySource.pub) continue;
        final release = releases[dependency.name];
        final hasUpdate =
            release?.checked == true && release?.unavailable == false
            ? projectVersionHasUpdate(dependency.version, release?.latest)
            : null;
        if (hasUpdate == null) {
          allCurrent = false;
        } else {
          hasUpdates |= hasUpdate;
        }
      }
    }
    return (hasUpdates, allCurrent && !hasUpdates);
  }
}
