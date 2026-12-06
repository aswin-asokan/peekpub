import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/main.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

enum AppLanguage { english, spanish, hindi, malayalam }

extension AppLanguageExtension on AppLanguage {
  String get label {
    switch (this) {
      case AppLanguage.english:
        return "English";
      case AppLanguage.spanish:
        return "Español";
      case AppLanguage.hindi:
        return "Hindi";
      case AppLanguage.malayalam:
        return "Malayalam";
    }
  }

  Locale get locale {
    switch (this) {
      case AppLanguage.english:
        return const Locale('en');
      case AppLanguage.spanish:
        return const Locale('es');
      case AppLanguage.hindi:
        return const Locale('hi');
      case AppLanguage.malayalam:
        return const Locale('ml');
    }
  }

  static AppLanguage fromCode(String code) {
    switch (code) {
      case 'es':
        return AppLanguage.spanish;
      case 'hi':
        return AppLanguage.hindi;
      case 'ml':
        return AppLanguage.malayalam;
      case 'en':
      default:
        return AppLanguage.english;
    }
  }
}

class LangPage extends StatelessWidget {
  const LangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = AppLanguageExtension.fromCode(
      Localizations.localeOf(context).languageCode,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(context.loc.language, style: context.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: context.colorScheme.surface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.loc.chooseLang, style: context.textTheme.titleSmall),
            const SizedBox(height: 12),
            RadioGroup<AppLanguage>(
              groupValue: selected,
              onChanged: (language) {
                if (language != null) MyApp.setLocale(context, language.locale);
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
    );
  }
}
