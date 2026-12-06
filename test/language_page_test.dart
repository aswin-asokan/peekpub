import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/lang_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  const languageTitles = {
    AppLanguage.english: 'Language',
    AppLanguage.spanish: 'Idioma',
    AppLanguage.hindi: 'भाषा',
    AppLanguage.malayalam: 'ഭാഷ',
  };

  for (final MapEntry(:key, :value) in languageTitles.entries) {
    testWidgets('loads app and Material strings for ${key.label}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: key.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const LangPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(value), findsOneWidget);
      final context = tester.element(find.byType(LangPage));
      expect(
        MaterialLocalizations.of(context),
        isA<GlobalMaterialLocalizations>(),
      );
      final radioGroup = tester.widget<RadioGroup<AppLanguage>>(
        find.byType(RadioGroup<AppLanguage>),
      );
      expect(radioGroup.groupValue, key);
    });
  }
}
