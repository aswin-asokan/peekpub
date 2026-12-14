import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/dynamic_palette.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit?>();
    return Scaffold(
      appBar: DetailAppBar(title: Text(context.loc.appearance)),
      body: AppLayout(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppStyles.itemGap),
            child: Column(
              spacing: AppStyles.sectionGap,
              children: [
                if (theme != null)
                  CustomContainer(
                    spacing: AppStyles.settingsGroupGap,
                    children: [
                      _DarkModeOption(theme: theme),
                      if (DynamicPalette.maybeOf(context)?.available ?? false)
                        _DynamicColorsOption(theme: theme),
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
    icon: Symbols.palette_rounded,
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
      icon: Symbols.dark_mode_rounded,
      title: context.loc.darkMode,
      value: enabled,
      onChanged: theme.state.saving
          ? null
          : (value) => _setDarkMode(context, value),
    );
  }
}
