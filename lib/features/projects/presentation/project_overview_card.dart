import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/domain/project_summary.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/update_status_colors.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';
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
    final accent = context.accentColor;
    final muted = context.mutedTextColor;
    final type = draft.members.any((member) => member.isFlutter)
        ? 'Flutter'
        : 'Dart';
    final source = !draft.importedFromPubspec
        ? loc.projectManual
        : draft.members.length == 1
        ? 'pubspec.yaml'
        : loc.projectPubspec;
    final sdkVersions = draft.members
        .map((member) => member.dartVersion)
        .toSet();
    final sdk = sdkVersions.length == 1 ? sdkVersions.single : '';
    final summary = summarizeProject(draft, (name) {
      final row = releases[name];
      return row == null
          ? null
          : (
              checked: row.checked,
              unavailable: row.unavailable,
              latest: row.latest,
              publishedAt: row.publishedAt,
              discontinued: row.discontinued,
            );
    }, now: DateTime.now());
    return OutlinedCard(
      borderColor: accent.withValues(alpha: dark ? .30 : .22),
      onTap: onOpen,
      padding: AppStyles.cardPadding,
      spacing: AppStyles.rowGap,
      children: [
        Row(
          spacing: AppStyles.languageGap,
          children: [
            Ink(
              padding: const EdgeInsets.all(AppStyles.smallGap),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: .22),
                borderRadius: BorderRadius.circular(AppStyles.languageGap),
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
                    style: context.textTheme.bodySmall?.copyWith(color: muted),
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
            MetadataBadge(loc.projectPackageCount(summary.packageCount)),
            if (sdk.isNotEmpty) MetadataBadge('SDK $sdk'),
            if (summary.hasUpdates)
              MetadataBadge(
                loc.updatesAvailable,
                icon: Icons.arrow_upward,
                updateStatus: UpdateStatus.updateAvailable,
              )
            else if (summary.allCurrent)
              MetadataBadge(
                loc.projectAllUpToDate,
                icon: Icons.check,
                updateStatus: UpdateStatus.upToDate,
              ),
            if (summary.warningCount > 0)
              PackageMaintenanceBadge(
                status: summary.hasDiscontinued
                    ? PackageMaintenance.discontinued
                    : PackageMaintenance.low,
                label: loc.projectWarnings(summary.warningCount),
              ),
          ],
        ),
      ],
    );
  }
}
