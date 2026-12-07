import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
import 'package:trelza_peekpub/features/settings/presentation/settings_links.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/export_logs_option.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

class Settings extends StatelessWidget {
  const Settings({super.key, required this.onLanguage, required this.onAbout});

  final VoidCallback onLanguage;
  final VoidCallback onAbout;
  @override
  Widget build(BuildContext context) {
    final logger = context.read<AppLogger?>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.settings, style: context.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: context.colorScheme.surface,
      ),
      body: AppLayout(
        maxWidth: ResponsiveLayout.settingsWidth,
        compactGutter: AppStyles.pageInset,
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppStyles.pageInset),
            child: Column(
              spacing: AppStyles.sectionGap,
              children: [
                CustomContainer(
                  children: [
                    AppBrandingLayout(
                      spacing: AppStyles.sectionGap,
                      text: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Trelza PeekPub",
                            style: context.textTheme.bodyLarge,
                          ),
                          Text(
                            context.loc.info,
                            style: context.textTheme.bodySmall,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.justify,
                          ),
                        ],
                      ),
                      logo: Image.asset(
                        'assets/logo/logo.png',
                        height: AppStyles.settingsLogoHeight,
                      ),
                    ),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.settingsGroupGap,
                  children: [
                    SettingsOptions(
                      icon: Icons.language,
                      title: context.loc.language,
                      onTap: onLanguage,
                    ),
                    SettingsOptions(
                      icon: Icons.info_outline,
                      title: context.loc.about,
                      onTap: onAbout,
                    ),
                    if (logger != null)
                      ExportLogsOption(exporter: LogExporter(logger)),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.settingsGroupGap,
                  children: [
                    SettingsOptions(
                      icon: Icons.share,
                      title: context.loc.share,
                      onTap: () => _share(context, logger),
                    ),
                    SettingsOptions(
                      icon: Icons.apps,
                      title: context.loc.more,
                      onTap: () {
                        openSettingsLink(
                          context,
                          "https://trelza-apps.vercel.app/",
                        );
                      },
                    ),
                    SettingsOptions(
                      icon: Icons.coffee_rounded,
                      title: context.loc.coffee,
                      onTap: () {
                        openSettingsLink(
                          context,
                          "https://buymeacoffee.com/aswin_asokan",
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _share(BuildContext context, AppLogger? logger) async {
  logger?.record(LogEvent.share, LogOutcome.started);
  try {
    final result = await SharePlus.instance.share(
      ShareParams(
        text:
            '${context.loc.shareInfo}, https://github.com/aswin-asokan/peekpub/releases',
        sharePositionOrigin: _shareOrigin(context),
      ),
    );
    logger?.record(LogEvent.share, switch (result.status) {
      ShareResultStatus.success => LogOutcome.succeeded,
      ShareResultStatus.dismissed => LogOutcome.cancelled,
      ShareResultStatus.unavailable => LogOutcome.unknown,
    });
  } catch (_) {
    logger?.record(
      LogEvent.share,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.loc.shareFailed)));
  }
}

Rect? _shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
