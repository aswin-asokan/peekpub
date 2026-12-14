import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/data/project_sdk_service.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';
import 'package:trelza_peekpub/shared/widgets/package_update.dart';

class ProjectMemberSection extends StatelessWidget {
  const ProjectMemberSection({
    super.key,
    required this.member,
    required this.onPackageSelected,
    required this.showMemberName,
    required this.showMemberVersion,
    required this.packages,
    required this.feeds,
    required this.onMarkUpdated,
    this.headerCard,
  });

  final ProjectMember member;
  final ValueChanged<String> onPackageSelected;
  final bool showMemberName;
  final bool showMemberVersion;
  final Map<String, ProjectPackage> packages;
  final Map<String, ProjectSdkFeed> feeds;
  final void Function(ProjectDependency, String)? onMarkUpdated;
  final Widget? headerCard;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final flutter = feeds[ProjectSdkService.flutter];
    final dart = member.isFlutter ? flutter : feeds[ProjectSdkService.dart];
    final visibleDependencies = member.visibleDependencies;
    final dependencies = visibleDependencies.where((entry) => !entry.dev);
    final devDependencies = visibleDependencies.where((entry) => entry.dev);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyles.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppStyles.sectionGap,
        children: [
          if (showMemberName)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppStyles.smallGap,
              runSpacing: AppStyles.tightGap,
              children: [
                Text(member.name, style: context.textTheme.titleMedium),
                if (showMemberVersion && member.version.isNotEmpty)
                  MetadataBadge(member.version),
              ],
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final sdkCards = [
                if (member.isFlutter)
                  _SdkCard(
                    flutter: true,
                    version: member.flutterVersion,
                    latest: flutter?.version,
                    stale: flutter?.stale ?? false,
                  ),
                _SdkCard(
                  flutter: false,
                  version: member.dartVersion,
                  latest: member.isFlutter ? dart?.bundledDart : dart?.version,
                  stale: dart?.stale ?? false,
                ),
              ];
              final header = headerCard;
              if (header != null) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppStyles.itemGap,
                  children: [
                    header,
                    _sdkCardsLayout(context, constraints, sdkCards),
                  ],
                );
              }
              return _sdkCardsLayout(context, constraints, sdkCards);
            },
          ),
          for (final (title, entries) in [
            (loc.projectDependencies, dependencies),
            (loc.projectDevDependencies, devDependencies),
          ])
            if (entries.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppStyles.itemGap,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppStyles.smallGap,
                    runSpacing: AppStyles.tightGap,
                    children: [
                      Text(title, style: context.textTheme.titleMedium),
                      MetadataBadge('(${entries.length})'),
                    ],
                  ),
                  for (final entry in entries)
                    _DependencyCard(
                      entry: entry,
                      release: packages[entry.name],
                      onTap: entry.source == DependencySource.pub
                          ? () => onPackageSelected(entry.name)
                          : null,
                      onMarkUpdated: onMarkUpdated,
                    ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _sdkCardsLayout(
    BuildContext context,
    BoxConstraints constraints,
    List<Widget> sdkCards,
  ) {
    final minCardWidth = 10 * MediaQuery.textScalerOf(context).scale(14);
    if (sdkCards.length == 2 &&
        constraints.maxWidth >= 2 * minCardWidth + AppStyles.itemGap) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppStyles.itemGap,
          children: [for (final card in sdkCards) Expanded(child: card)],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppStyles.itemGap,
      children: sdkCards,
    );
  }
}

class _SdkCard extends StatelessWidget {
  const _SdkCard({
    required this.flutter,
    required this.version,
    required this.latest,
    required this.stale,
  });

  final bool flutter;
  final String version;
  final String? latest;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final accent = context.accentColor;
    final hasUpdate = projectVersionHasUpdate(version, latest);
    return OutlinedCard(
      children: [
        Row(
          spacing: AppStyles.smallGap,
          children: [
            Expanded(
              child: Text(
                flutter ? 'Flutter' : 'Dart',
                style: context.textTheme.titleMedium,
              ),
            ),
            if (flutter)
              ColorFiltered(
                colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
                child: const FlutterLogo(size: 26),
              )
            else
              Icon(Symbols.code_rounded, color: accent),
          ],
        ),
        if (version.isEmpty)
          Text(loc.projectUnknown, style: context.textTheme.bodySmall)
        else
          MetadataBadge(version),
        Text(
          latest == null
              ? loc.projectUnavailable
              : '${loc.projectLatest}: $latest',
          style: context.textTheme.bodySmall,
        ),
        if (hasUpdate != null) UpdateStatusBadge(hasUpdate: hasUpdate),
        if (stale) Text(loc.projectStale, style: context.textTheme.bodySmall),
      ],
    );
  }
}

class _DependencyCard extends StatelessWidget {
  const _DependencyCard({
    required this.entry,
    required this.release,
    required this.onTap,
    required this.onMarkUpdated,
  });

  final ProjectDependency entry;
  final ProjectPackage? release;
  final VoidCallback? onTap;
  final void Function(ProjectDependency, String)? onMarkUpdated;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;

    final pub = entry.source == DependencySource.pub;
    final latest = pub ? release?.latest : null;
    final date = pub ? release?.publishedAt : null;
    final warning = packageMaintenanceWarning(
      publishedAt: date,
      discontinued: pub ? release?.discontinued : null,
      now: DateTime.now(),
    );
    final hasUpdate = projectVersionHasUpdate(entry.version, latest);
    final versionLabel = entry.version.isNotEmpty
        ? (hasUpdate == true && latest != null
              ? '${entry.version} \u2192 $latest'
              : entry.version)
        : (latest != null ? '${loc.projectLatest}: $latest' : null);
    final showMarkUpdated = latest != null && entry.canMarkUpdated(latest);
    final source = switch (entry.source) {
      DependencySource.git => 'Git',
      DependencySource.path => loc.projectSourcePath,
      DependencySource.hosted => loc.projectSourceHosted,
      DependencySource.workspace => loc.projectSourceWorkspace,
      DependencySource.overridden => loc.projectSourceOverride,
      DependencySource.pub || DependencySource.sdk => null,
    };
    return OutlinedCard(
      onTap: onTap,
      children: [
        Row(
          spacing: AppStyles.smallGap,
          children: [
            Expanded(
              child: Text(entry.name, style: context.textTheme.titleMedium),
            ),
            if (pub)
              Icon(
                Symbols.chevron_right_rounded,
                color: context.textTheme.bodySmall?.color,
              ),
          ],
        ),
        if (source != null ||
            versionLabel != null ||
            hasUpdate != null ||
            warning != null)
          Wrap(
            spacing: AppStyles.smallGap,
            runSpacing: AppStyles.smallGap,
            children: [
              if (source != null) MetadataBadge(source),
              if (versionLabel != null) MetadataBadge(versionLabel),
              if (hasUpdate != null) UpdateStatusBadge(hasUpdate: hasUpdate),
              if (warning != null) PackageMaintenanceBadge(status: warning),
            ],
          ),
        if (pub && release?.checked != true)
          Text(
            release?.unavailable == true
                ? loc.projectUnavailable
                : loc.projectWaiting,
            style: context.textTheme.bodySmall,
          ),
        if (pub && release?.checked == true && release?.unavailable == true)
          Text(loc.projectStale, style: context.textTheme.bodySmall),
        if (date != null || showMarkUpdated) ...[
          const Divider(),
          PackageUpdateFooter(
            dateLabel: date == null
                ? null
                : '${loc.projectReleaseDate} · ${context.formatShortDate(date)}',
            showAction: showMarkUpdated,
            onMarkUpdated: onMarkUpdated == null || !showMarkUpdated
                ? null
                : () => onMarkUpdated!(entry, latest),
          ),
        ],
      ],
    );
  }
}
