import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trelza_peekpub/core/app_metadata.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/platform.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/settings_links.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';

class Settings extends StatelessWidget {
  const Settings({
    super.key,
    this.onAppearance,
    this.onNotifications,
    this.onData,
    this.onHelp,
  });

  final VoidCallback? onAppearance;
  final VoidCallback? onNotifications;
  final VoidCallback? onData;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final logger = context.read<AppLogger?>();
    final theme = context.watch<ThemeCubit?>();
    final favorites = context.read<FavoritesCubit?>();
    final transfer = context.read<AppDataTransfer?>();
    final notifications = context.read<FavoriteNotifications?>();
    final hasAppearance = theme != null;
    final hasData = logger != null || (favorites != null && transfer != null);
    final hasNotifications = notifications != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.settings),
        automaticallyImplyLeading: false,
      ),
      body: AppLayout(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppStyles.itemGap),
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
                            AppMetadata.name,
                            style: context.textTheme.titleLarge,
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
                    if (hasAppearance)
                      SelectableRow(
                        value: 'appearance',
                        child: SettingsOptions(
                          icon: Symbols.palette_rounded,
                          title: context.loc.appearance,
                          onTap: onAppearance,
                        ),
                      ),
                    if (hasNotifications)
                      SelectableRow(
                        value: 'settingsNotifications',
                        child: SettingsOptions(
                          icon: Symbols.notifications_rounded,
                          title: context.loc.notificationSettings,
                          onTap: onNotifications,
                        ),
                      ),
                    if (hasData)
                      SelectableRow(
                        value: 'settingsData',
                        child: SettingsOptions(
                          icon: Symbols.download_rounded,
                          title: context.loc.dataAndBackup,
                          onTap: onData,
                        ),
                      ),
                    SelectableRow(
                      value: 'settingsHelp',
                      child: SettingsOptions(
                        icon: Symbols.help_rounded,
                        title: context.loc.help,
                        onTap: onHelp,
                      ),
                    ),
                  ],
                ),
                CustomContainer(
                  spacing: AppStyles.settingsGroupGap,
                  children: [
                    SettingsOptions(
                      icon: Symbols.share_rounded,
                      title: context.loc.share,
                      showChevron: false,
                      onTap: () => _share(context, logger),
                    ),
                    SettingsOptions(
                      icon: Symbols.coffee_rounded,
                      title: context.loc.coffee,
                      showChevron: false,
                      onTap: () {
                        openSettingsLink(context, AppMetadata.support);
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
        text: '${context.loc.shareInfo}, ${AppMetadata.releases}',
        sharePositionOrigin: _shareOrigin(context),
      ),
    );
    logger?.record(LogEvent.share, switch (result.status) {
      ShareResultStatus.success => LogOutcome.succeeded,
      ShareResultStatus.dismissed => LogOutcome.cancelled,
      ShareResultStatus.unavailable => LogOutcome.unknown,
    });
    if (context.mounted &&
        isDesktop &&
        result.status == ShareResultStatus.unavailable) {
      _offerCopy(context, AppMetadata.name);
    }
  } catch (_) {
    logger?.record(
      LogEvent.share,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    if (!context.mounted) return;
    if (isDesktop) {
      _offerCopy(context, context.loc.shareFailed);
    } else {
      context.showMessage(context.loc.shareFailed);
    }
  }
}

void _offerCopy(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      action: SnackBarAction(
        label: context.loc.copyLink,
        onPressed: () async {
          try {
            await Clipboard.setData(
              const ClipboardData(text: AppMetadata.releases),
            );
            if (context.mounted) context.showMessage(context.loc.linkCopied);
          } catch (_) {
            if (context.mounted) context.showMessage(context.loc.shareFailed);
          }
        },
      ),
    ),
  );
}

Rect? _shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
