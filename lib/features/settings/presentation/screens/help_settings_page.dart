import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/platform.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';

/// Displays a structured, bullet-pointed guide explaining how to use PeekPub.
class HelpSettingsPage extends StatelessWidget {
  const HelpSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final sections = [
      _HelpSectionData(
        icon: Symbols.search_rounded,
        title: loc.helpBrowseTitle,
        summary: loc.helpBrowseSummary,
        groups: [
          _HelpBulletGroup(
            bullets: [
              loc.helpBrowseStep1,
              loc.helpBrowseStep2,
              loc.helpBrowseStep3,
            ],
          ),
        ],
      ),
      _HelpSectionData(
        icon: Symbols.info_rounded,
        title: loc.helpPackageTitle,
        summary: loc.helpPackageSummary,
        groups: [
          _HelpBulletGroup(
            bullets: [
              loc.helpPackageStep1,
              loc.helpPackageStep2,
              loc.helpPackageStep3,
            ],
          ),
        ],
      ),
      _HelpSectionData(
        icon: Symbols.favorite_rounded,
        title: loc.helpFavoritesTitle,
        summary: loc.helpFavoritesSummary,
        groups: [
          _HelpBulletGroup(
            heading: loc.helpFavoritesAddTitle,
            bullets: [
              loc.helpFavoritesAddStep1,
              loc.helpFavoritesAddStep2,
              loc.helpFavoritesAddStep3,
            ],
          ),
          _HelpBulletGroup(
            heading: loc.helpFavoritesDeleteTitle,
            bullets: [loc.helpFavoritesDeleteStep1],
          ),
          _HelpBulletGroup(
            heading: loc.helpFavoritesTagsTitle,
            bullets: [
              loc.helpFavoritesTagUpToDate,
              loc.helpFavoritesTagUpdate,
              loc.helpFavoritesTagLowMaint,
              loc.helpFavoritesTagDiscontinued,
            ],
          ),
        ],
      ),
      _HelpSectionData(
        icon: Symbols.folder_rounded,
        title: loc.helpProjectsTitle,
        summary: loc.helpProjectsSummary,
        groups: [
          _HelpBulletGroup(
            heading: loc.helpProjectsCreateTitle,
            bullets: [
              loc.helpProjectsCreateStep1,
              loc.helpProjectsCreateStep2,
              loc.helpProjectsCreateStep3,
            ],
          ),
          _HelpBulletGroup(
            heading: loc.helpProjectsManageTitle,
            bullets: [loc.helpProjectsManageStep1, loc.helpProjectsManageStep2],
          ),
          _HelpBulletGroup(
            heading: loc.helpProjectsTagsTitle,
            bullets: [
              loc.helpProjectsTagStatus,
              loc.helpProjectsTagHealth,
              loc.helpProjectsTagDev,
              loc.helpProjectsTagHosted,
              loc.helpProjectsTagPath,
              loc.helpProjectsTagWorkspace,
              loc.helpProjectsTagOverride,
            ],
          ),
        ],
      ),
      _HelpSectionData(
        icon: Symbols.settings_rounded,
        title: loc.helpSettingsTitle,
        summary: loc.helpSettingsSummary,
        groups: [
          _HelpBulletGroup(
            bullets: [
              loc.helpSettingsStep1,
              loc.helpSettingsStep2,
              if (isDesktop) loc.desktopChecks,
              loc.helpSettingsStep3,
            ],
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: DetailAppBar(title: Text(loc.help)),
      body: SafeArea(
        top: false,
        child: AppLayout(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppStyles.itemGap),
              child: Column(
                spacing: AppStyles.sectionGap,
                children: [
                  CustomContainer(
                    children: [
                      Text(loc.helpIntro, style: context.textTheme.bodyMedium),
                    ],
                  ),
                  for (final section in sections)
                    _HelpSectionCard(section: section),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpSectionData {
  const _HelpSectionData({
    required this.icon,
    required this.title,
    required this.summary,
    required this.groups,
  });

  final IconData icon;
  final String title;
  final String summary;
  final List<_HelpBulletGroup> groups;
}

class _HelpBulletGroup {
  const _HelpBulletGroup({this.heading, required this.bullets});

  final String? heading;
  final List<String> bullets;
}

class _HelpSectionCard extends StatelessWidget {
  const _HelpSectionCard({required this.section});

  final _HelpSectionData section;

  @override
  Widget build(BuildContext context) {
    final mutedStyle = context.textTheme.bodyMedium?.copyWith(
      color: context.mutedTextColor,
    );

    return CustomContainer(
      spacing: AppStyles.itemGap,
      children: [
        Row(
          spacing: AppStyles.rowGap,
          children: [
            Icon(
              section.icon,
              size: AppStyles.settingsIconSize,
              color: context.colorScheme.primary,
            ),
            Expanded(
              child: Text(section.title, style: context.textTheme.titleMedium),
            ),
          ],
        ),
        Text(section.summary, style: mutedStyle),
        for (final group in section.groups) _HelpGroupBlock(group: group),
      ],
    );
  }
}

class _HelpGroupBlock extends StatelessWidget {
  const _HelpGroupBlock({required this.group});

  final _HelpBulletGroup group;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppStyles.tightGap,
      children: [
        if (group.heading != null)
          Padding(
            padding: const EdgeInsets.only(top: AppStyles.tightGap),
            child: Text(
              group.heading!,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        for (final bullet in group.bullets)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyles.smallGap,
            children: [
              Text('•', style: context.textTheme.bodyMedium),
              Expanded(
                child: Text(bullet, style: context.textTheme.bodyMedium),
              ),
            ],
          ),
      ],
    );
  }
}
