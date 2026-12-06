import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/locale_cubit.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

class LangPage extends StatelessWidget {
  const LangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LocaleCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.language, style: context.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: context.colorScheme.surface,
      ),
      body: AppLayout(
        maxWidth: ResponsiveLayout.settingsWidth,
        compactGutter: AppStyles.pageInset,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppStyles.pageInset),
          children: [
            Text(context.loc.chooseLang, style: context.textTheme.titleSmall),
            const SizedBox(height: AppStyles.languageGap),
            RadioGroup<AppLanguage>(
              groupValue: state.language,
              onChanged: (language) {
                if (language != null) {
                  context.read<LocaleCubit>().select(language);
                }
              },
              child: Column(
                children: [
                  for (final language in AppLanguage.values)
                    RadioListTile<AppLanguage>(
                      title: Text(
                        language.label,
                        style: context.textTheme.bodyMedium,
                      ),
                      value: language,
                      fillColor: WidgetStatePropertyAll(
                        context.colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: state.saveFailed
          ? SafeArea(
              top: false,
              minimum: const EdgeInsets.symmetric(vertical: AppStyles.smallGap),
              child: AppLayout(
                maxWidth: ResponsiveLayout.settingsWidth,
                compactGutter: AppStyles.pageInset,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Text(context.loc.languageSaveFailed),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<LocaleCubit>().select(state.language),
                      child: Text(context.loc.retry),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
