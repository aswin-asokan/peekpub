import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/dynamic_palette.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_toggle.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'dynamic colors require both palettes and preserve settings and navigation',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'dark_mode': false,
        'language_code': 'ml',
      });
      final prefs = await SharedPreferences.getInstance();
      final logger = AppLogger(_TestLogStore());
      final cubit = ThemeCubit(prefs, logger);
      addTearDown(cubit.close);
      final light = ColorScheme.fromSeed(seedColor: Colors.green);
      final dark = ColorScheme.fromSeed(
        seedColor: Colors.green,
        brightness: Brightness.dark,
      );
      Future<void> pump(ColorScheme? a, ColorScheme? b) async {
        await tester.pumpWidget(
          BlocProvider.value(
            value: cubit,
            child: DynamicPalette(
              light: a,
              dark: b,
              child: Builder(
                builder: (context) {
                  final state = context.watch<ThemeCubit>().state;
                  final themes = DynamicPalette.maybeOf(context)!
                      .themes(state.useDynamicColor);
                  return MaterialApp(
                    theme: themes.light,
                    darkTheme: themes.dark,
                    themeMode: state.mode,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    home: Settings(onLanguage: () {}, onAbout: () {}),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      final label = find.text('Dynamic colors');
      final settings = find.byType(Settings);
      ColorScheme scheme() => Theme.of(tester.element(settings)).colorScheme;
      await pump(null, null);
      expect(label, findsNothing);
      await pump(light, null);
      expect(label, findsNothing);
      await pump(light, dark);
      expect(scheme(), lightmode.colorScheme);
      final navigator = tester.state(find.byType(Navigator));
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(scheme(), light);
      await tester.tap(find.text('Dark mode'));
      await tester.pumpAndSettle();
      expect(scheme(), dark);
      await pump(null, dark);
      expect(label, findsNothing);
      expect(scheme(), darkmode.colorScheme);
      await prefs.reload();
      final restored = ThemeCubit(prefs, logger);
      addTearDown(restored.close);
      expect(restored.state.useDynamicColor, isTrue);
      expect(restored.state.mode, ThemeMode.dark);
      expect(prefs.getString('language_code'), 'ml');
      await pump(light, dark);
      expect(scheme(), dark);
      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(scheme(), darkmode.colorScheme);
      expect(prefs.getBool('dynamic_color'), isFalse);
      expect(tester.state(find.byType(Navigator)), same(navigator));
    },
  );

  test('failed dynamic save restores both preferences and blocks overlapping writes', () async {
    final cubit = ThemeCubit(_FailingPreferences(), AppLogger(_TestLogStore()));
    addTearDown(cubit.close);
    final previous = cubit.state;
    final saving = cubit.setDynamicColor(true);
    expect(cubit.state.saving, isTrue);
    expect(cubit.state.useDynamicColor, isTrue);
    final overlap = cubit.setDarkMode(false);
    expect(await saving, isFalse);
    expect(await overlap, isFalse);
    expect(cubit.state, previous);
  });

  testWidgets(
    'dark mode follows the system until changed and saves the choice',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.platformBrightnessTestValue = Brightness.light;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final logger = AppLogger(_TestLogStore());
      final theme = ThemeCubit(preferences, logger);
      addTearDown(theme.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: theme,
          child: BlocSelector<ThemeCubit, ThemeState, ThemeMode>(
            selector: (state) => state.mode,
            builder: (context, mode) => MaterialApp(
              theme: lightmode,
              darkTheme: darkmode,
              themeMode: mode,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Settings(onLanguage: () {}, onAbout: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggle = find.descendant(
        of: find.widgetWithText(SettingsToggle, 'Dark mode'),
        matching: find.byType(Switch),
      );
      bool switchValue() => tester.widget<Switch>(toggle).value;
      Brightness brightness() => Theme.of(tester.element(toggle)).brightness;

      final label = find.text('Dark mode');
      expect(label, findsOneWidget);
      expect(switchValue(), isFalse);
      final darkModeRow = find.ancestor(of: label, matching: find.byType(Row));
      final languageRow = find.ancestor(
        of: find.text('Language'),
        matching: find.byType(Row),
      );
      expect(
        tester.getSize(darkModeRow).height,
        tester.getSize(languageRow).height,
      );
      expect(
        tester.getTopLeft(label).dx,
        tester.getTopLeft(find.text('Language')).dx,
      );
      expect(
        tester.getSize(toggle).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      platform.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(switchValue(), isTrue);

      await tester.tap(label);
      await tester.pumpAndSettle();
      expect(switchValue(), isFalse);
      expect(brightness(), Brightness.light);
      expect(preferences.getBool('dark_mode'), isFalse);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(switchValue(), isTrue);
      expect(brightness(), Brightness.dark);
      expect(preferences.getBool('dark_mode'), isTrue);

      platform.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.dark);
      await preferences.reload();
      final restored = ThemeCubit(preferences, logger);
      addTearDown(restored.close);
      expect(restored.state.mode, ThemeMode.dark);
    },
  );
}

class _TestLogStore implements LogStore {
  @override
  Future<void> append(String day, String line) async {}

  @override
  Future<List<String>> days() async => [];

  @override
  Future<void> delete(String day) async {}

  @override
  Future<String> read(String day) async => '';
}

class _FailingPreferences extends Fake implements SharedPreferences {
  @override
  bool? getBool(String key) => key == 'dark_mode';
  @override
  Future<bool> setBool(String key, bool value) async => false;
}
