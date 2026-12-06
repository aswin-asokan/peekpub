import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/features/settings/data/shared_preferences_locale_repository.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/locale_cubit.dart';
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
          locale: Locale(key.code),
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

  testWidgets('selecting a language updates the active page and preference', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'language_code': 'en'});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      BlocProvider(
        create: (_) =>
            LocaleCubit(SharedPreferencesLocaleRepository(preferences)),
        child: BlocBuilder<LocaleCubit, AppLanguage>(
          builder: (_, language) => MaterialApp(
            locale: Locale(language.code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const LangPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(find.text('Idioma'), findsOneWidget);
    expect(preferences.getString('language_code'), 'es');
    final group = tester.widget<RadioGroup<AppLanguage>>(
      find.byType(RadioGroup<AppLanguage>),
    );
    expect(group.groupValue, AppLanguage.spanish);
  });
}
