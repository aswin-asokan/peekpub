import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/features/settings/data/shared_preferences_locale_repository.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/locale_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/lang_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  const packageLabels = {
    'en': ('No description available', 'GitHub page'),
    'es': ('Sin descripción', 'Página de GitHub'),
    'hi': ('विवरण उपलब्ध नहीं है', 'GitHub पेज'),
    'ml': ('വിവരണം ലഭ്യമല്ല', 'GitHub പേജ്'),
  };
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
      await tester.pumpWidget(_languageApp(_TestLocales(key)));
      await tester.pumpAndSettle();

      expect(find.text(value), findsOneWidget);
      final context = tester.element(find.byType(LangPage));
      final loc = AppLocalizations.of(context)!;
      expect((loc.noDescription, loc.githubPage), packageLabels[key.code]);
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
      _languageApp(SharedPreferencesLocaleRepository(preferences)),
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

  testWidgets('shows the failed save and retries it on a short screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(640, 320));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _TestLocales(AppLanguage.english)..failNextWrite = true;
    await tester.pumpWidget(_languageApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(find.text('Idioma'), findsOneWidget);
    expect(repository.read(), AppLanguage.english);
    final error = find.text('No se pudo guardar el idioma seleccionado.');
    final retry = find.text('Reintentar');
    expect(error.hitTestable(), findsOneWidget);
    expect(retry.hitTestable(), findsOneWidget);

    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(repository.read(), AppLanguage.spanish);
    expect(error, findsNothing);
    expect(retry, findsNothing);
  });
}

Widget _languageApp(LocaleRepository repository) => BlocProvider(
  create: (_) => LocaleCubit(repository),
  child: BlocBuilder<LocaleCubit, LocaleState>(
    buildWhen: (previous, current) => previous.language != current.language,
    builder: (_, state) => MaterialApp(
      locale: Locale(state.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const LangPage(),
    ),
  ),
);

class _TestLocales implements LocaleRepository {
  _TestLocales(this._stored);

  AppLanguage _stored;
  bool failNextWrite = false;

  @override
  AppLanguage read() => _stored;

  @override
  Future<void> save(AppLanguage language) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('Write failed');
    }
    _stored = language;
  }
}
