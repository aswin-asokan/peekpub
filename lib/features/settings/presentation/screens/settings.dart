import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trelza_peekpub/core/app_metadata.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
import 'package:trelza_peekpub/core/themes/dynamic_palette.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_notifications_option.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/settings_links.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/app_data_options.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/export_logs_option.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/favorite_notifications_option.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';

class Settings extends StatelessWidget {
  const Settings({super.key, required this.onLanguage, required this.onAbout});

  final VoidCallback onLanguage;
  final VoidCallback onAbout;
  @override
  Widget build(BuildContext context) {
    final logger = context.read<AppLogger?>();
    final theme = context.watch<ThemeCubit?>();
    final favorites = context.read<FavoritesCubit?>();
    final transfer = context.read<AppDataTransfer?>();
    final notifications = context.read<FavoriteNotifications?>();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.settings),
        automaticallyImplyLeading: false,
      ),
      body: AppLayout(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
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
                    if (theme != null) ...[
                      _DarkModeOption(theme: theme),
                      if (DynamicPalette.maybeOf(context)?.available ?? false)
                        _DynamicColorsOption(theme: theme),
                    ],
                    SettingsOptions(
                      icon: HugeIcons.strokeRoundedLanguageSquare,
                      title: context.loc.language,
                      onTap: onLanguage,
                    ),
                    SettingsOptions(
                      icon: HugeIcons.strokeRoundedInfo,
                      title: context.loc.about,
                      onTap: onAbout,
                    ),
                    if (logger != null)
                      ExportLogsOption(exporter: LogExporter(logger)),
                  ],
                ),
                if (favorites != null && transfer != null)
                  CustomContainer(
                    spacing: AppStyles.settingsGroupGap,
                    children: [
                      AppDataOptions(transfer: transfer, favorites: favorites),
                      if (notifications != null &&
                          context.read<ProjectsRepository?>() != null)
                        const ProjectNotificationsOption(),
                      if (notifications != null)
                        const FavoriteNotificationsOption(),
                    ],
                  ),
                CustomContainer(
                  spacing: AppStyles.settingsGroupGap,
                  children: [
                    SettingsOptions(
                      icon: HugeIcons.strokeRoundedShare08,
                      title: context.loc.share,
                      onTap: () => _share(context, logger),
                    ),
                    SettingsOptions(
                      icon: HugeIcons.strokeRoundedShare08,
                      title: context.loc.more,
                      onTap: () {
                        openSettingsLink(context, AppMetadata.website);
                      },
                    ),
                    SettingsOptions(
                      icon: HugeIcons.strokeRoundedCoffee03,
                      title: context.loc.coffee,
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

class _DynamicColorsOption extends StatelessWidget {
  const _DynamicColorsOption({required this.theme});
  final ThemeCubit theme;

  @override
  Widget build(BuildContext context) => SettingsToggle(
    icon: HugeIcons.strokeRoundedPaintBoard,
    title: context.loc.dynamicColors,
    value: theme.state.useDynamicColor,
    onChanged: theme.state.saving
        ? null
        : (value) async {
            final saved = await theme.setDynamicColor(value);
            if (!saved && context.mounted) {
              context.showMessage(context.loc.themeSaveFailed);
            }
          },
  );
}

class _DarkModeOption extends StatelessWidget {
  const _DarkModeOption({required this.theme});

  final ThemeCubit theme;

  Future<void> _setDarkMode(BuildContext context, bool enabled) async {
    final saved = await theme.setDarkMode(enabled);
    if (saved || !context.mounted) return;

    context.showMessage(context.loc.themeSaveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = switch (theme.state.mode) {
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };

    return SettingsToggle(
      icon: HugeIcons.strokeRoundedMoon02,
      title: context.loc.darkMode,
      value: enabled,
      onChanged: theme.state.saving
          ? null
          : (value) => _setDarkMode(context, value),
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
  } catch (_) {
    logger?.record(
      LogEvent.share,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    if (!context.mounted) return;
    context.showMessage(context.loc.shareFailed);
  }
}

Rect? _shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
