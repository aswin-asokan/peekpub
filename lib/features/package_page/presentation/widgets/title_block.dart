import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/link_button.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';
import 'package:url_launcher/url_launcher.dart';

class TitleBlock extends StatelessWidget {
  const TitleBlock({
    super.key,
    required this.title,
    required this.version,
    required this.pubdevLink,
    required this.documentationLink,
    this.repositoryLink,
    this.homepageLink,
    this.maintenance,
    this.launchLink = launchUrl,
  });

  final String title;
  final String version;
  final String pubdevLink;
  final String documentationLink;
  final String? repositoryLink;
  final String? homepageLink;
  final PackageMaintenance? maintenance;
  final Future<bool> Function(Uri) launchLink;

  static Uri? _webLink(String? link) {
    if (link == null) return null;
    final uri = Uri.tryParse(link.trim());
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    return uri;
  }

  static String? _provider(Uri? uri) => switch (uri?.host) {
    'github.com' || 'www.github.com' => 'GitHub',
    'gitlab.com' || 'www.gitlab.com' => 'GitLab',
    'bitbucket.org' || 'www.bitbucket.org' => 'Bitbucket',
    _ => null,
  };

  static Uri _destination(Uri uri) =>
      uri.replace(path: uri.path.replaceFirst(RegExp(r'/+$'), ''));

  Future<void> _openLink(BuildContext context, Uri url) async {
    final logger = context.read<AppLogger?>();
    logger?.record(LogEvent.externalLink, LogOutcome.started);
    try {
      if (await launchLink(url)) {
        logger?.record(LogEvent.externalLink, LogOutcome.succeeded);
        return;
      }
    } catch (_) {
      // Show the same message when the launcher throws or returns false.
    }
    logger?.record(
      LogEvent.externalLink,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.loc.linkOpenFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final maintenance = this.maintenance;
    final repository = _webLink(repositoryLink);
    final homepage = _webLink(homepageLink);
    final source = repository ?? homepage;
    final sourceLabel =
        _provider(source) ??
        (repository == null && homepage != null
            ? context.loc.packageHomepage
            : context.loc.packageRepository);
    final separateHomepage =
        repository != null &&
        homepage != null &&
        _destination(repository) != _destination(homepage);

    Widget button(String label, Uri? url, {bool primary = false}) => LinkButton(
      title: label,
      primary: primary,
      onPress: url == null ? null : () => _openLink(context, url),
    );

    Widget row(Widget first, Widget second) => Row(
      spacing: AppStyles.itemGap,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
    final sourceButton = button(sourceLabel, source);

    return CustomContainer(
      children: [
        Text(title, style: context.textTheme.titleLarge),
        const SizedBox(height: AppStyles.tightGap),
        Wrap(
          spacing: AppStyles.itemGap,
          runSpacing: AppStyles.tightGap,
          children: [
            MetadataBadge('v$version'),
            if (maintenance != null)
              PackageMaintenanceBadge(status: maintenance),
          ],
        ),
        const SizedBox(height: AppStyles.itemGap),
        row(
          button('Pub.dev', _webLink(pubdevLink), primary: true),
          button('Docs', _webLink(documentationLink)),
        ),
        if (separateHomepage)
          LayoutBuilder(
            builder: (context, constraints) {
              final homepageButton = button(
                context.loc.packageHomepage,
                homepage,
              );
              if (constraints.maxWidth <
                  MediaQuery.textScalerOf(context).scale(260)) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [sourceButton, homepageButton],
                );
              }
              return row(sourceButton, homepageButton);
            },
          )
        else
          SizedBox(width: double.infinity, child: sourceButton),
      ],
    );
  }
}
