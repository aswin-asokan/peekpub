import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/link_button.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class TitleBlock extends StatelessWidget {
  const TitleBlock({
    super.key,
    required this.title,
    required this.version,
    required this.pubdevLink,
    required this.documentationLink,
    required this.githubLink,
    this.maintenance,
    this.launchLink = launchUrl,
  });

  final String title;
  final String version;
  final String pubdevLink;
  final String documentationLink;
  final String? githubLink;
  final PackageMaintenance? maintenance;
  final Future<bool> Function(Uri) launchLink;

  Future<void> _openLink(
    BuildContext context,
    String? link, {
    required String unavailableMessage,
  }) async {
    final logger = context.read<AppLogger?>();
    logger?.record(LogEvent.externalLink, LogOutcome.started);
    final url = link == null ? null : Uri.tryParse(link);
    var message = unavailableMessage;
    if (url != null &&
        (url.scheme == 'https' || url.scheme == 'http') &&
        url.host.isNotEmpty) {
      message = context.loc.linkOpenFailed;
      try {
        if (await launchLink(url)) {
          logger?.record(LogEvent.externalLink, LogOutcome.succeeded);
          return;
        }
      } catch (_) {
        // Show the same message when the launcher throws or returns false.
      }
    }

    logger?.record(
      LogEvent.externalLink,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: context.colorScheme.primary,
        content: Text(message, style: context.textTheme.bodySmall),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final maintenance = this.maintenance;
    return CustomContainer(
      children: [
        Text(title, style: context.textTheme.bodyLarge),
        const SizedBox(height: AppStyles.tightGap),
        Wrap(
          spacing: AppStyles.itemGap,
          runSpacing: AppStyles.tightGap,
          children: [
            _label(
              context,
              'v$version',
              colors.primary,
              AppStyles.versionBadgeWidth,
            ),
            if (maintenance != null)
              PackageMaintenanceBadge(status: maintenance),
          ],
        ),
        const SizedBox(height: AppStyles.itemGap),
        Row(
          children: [
            Expanded(
              child: LinkButton(
                onPress: () => _openLink(
                  context,
                  pubdevLink,
                  unavailableMessage: context.loc.notavailable,
                ),
                color: colors.primary,
                title: 'Pub.dev',
              ),
            ),
            const SizedBox(width: AppStyles.itemGap),
            Expanded(
              child: LinkButton(
                onPress: () => _openLink(
                  context,
                  documentationLink,
                  unavailableMessage: context.loc.notavailable,
                ),
                color: colors.tertiary,
                title: 'Docs',
              ),
            ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: LinkButton(
            onPress: () => _openLink(
              context,
              githubLink,
              unavailableMessage: context.loc.noGit,
            ),
            color: colors.surface,
            title: 'GitHub',
          ),
        ),
      ],
    );
  }

  Widget _label(BuildContext context, String text, Color color, double width) {
    return Container(
      padding: const EdgeInsets.all(AppStyles.badgeInset),
      constraints: BoxConstraints(minWidth: width),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppStyles.smallRadius),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.textTheme.labelSmall,
      ),
    );
  }
}
