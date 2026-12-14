import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openSettingsLink(BuildContext context, String url) async {
  final logger = context.read<AppLogger?>();
  logger?.record(LogEvent.externalLink, LogOutcome.started);
  try {
    if (await launchUrl(Uri.parse(url))) {
      logger?.record(LogEvent.externalLink, LogOutcome.succeeded);
      return;
    }
  } catch (_) {
    // Device launch errors follow the same user-visible path as a failed launch.
  }
  logger?.record(
    LogEvent.externalLink,
    LogOutcome.failed,
    failure: LogFailure.unavailable,
  );
  if (!context.mounted) return;
  context.showMessage(context.loc.linkOpenFailed);
}
