import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/platforms.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/title_block.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/version_info.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class PackageDetailsContent extends StatelessWidget {
  const PackageDetailsContent({
    super.key,
    required this.packageName,
    required this.packageVersion,
    required this.packageDescription,
    required this.details,
  });

  final String packageName;
  final String packageVersion;
  final String packageDescription;
  final PackageDetails details;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final release = details.publishedAt;
    final date = release == null || release.isAfter(now)
        ? context.loc.notavailable
        : context.loc.packageReleaseDate(release.toUtc());
    const platforms = [
      PlatformType.windows,
      PlatformType.android,
      PlatformType.ios,
      PlatformType.web,
      PlatformType.macos,
      PlatformType.linux,
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: AppStyles.pageInset),
      child: Column(
        spacing: AppStyles.sectionGap,
        children: [
          TitleBlock(
            title: packageName,
            version: packageVersion,
            pubdevLink: details.pubDevLink,
            documentationLink: details.documentationLink,
            githubLink: details.githubLink,
            maintenance: classifyPackageMaintenance(
              publishedAt: release,
              isDiscontinued:
                  details.isDiscontinued ??
                  packageDescription == 'Discontinued',
              now: now,
            ),
          ),
          CustomContainer(
            children: [
              VersionDate(
                date: date,
                sdkVersion: details.sdkVersion ?? context.loc.notavailable,
              ),
              Divider(
                color: context.colorScheme.surfaceTint,
                thickness: AppStyles.dividerThickness,
              ),
              VersionInfo(
                title: 'Flutter ${context.loc.version}',
                info: details.flutterVersion ?? context.loc.notavailable,
              ),
            ],
          ),
          CustomContainer(
            spacing: AppStyles.itemGap,
            children: [
              Text(context.loc.platforms, style: context.textTheme.bodyMedium),
              if (details.platforms.isEmpty)
                Text(
                  context.loc.notavailable,
                  style: context.textTheme.bodySmall,
                )
              else
                Wrap(
                  spacing: AppStyles.tightGap,
                  runSpacing: AppStyles.tightGap,
                  children: [
                    for (final platform in platforms)
                      if (details.platforms.contains(platform.name))
                        Platforms(platform: platform),
                  ],
                ),
            ],
          ),
          CustomContainer(
            children: [
              Text(
                context.loc.description,
                style: context.textTheme.bodyMedium,
              ),
              Text(packageDescription, style: context.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
