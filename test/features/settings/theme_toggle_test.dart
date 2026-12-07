import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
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
              theme: ThemeData(
                colorScheme: const ColorScheme.light(
                  secondary: Color(0xfff4f5f6),
                  onTertiary: Color(0xff696c6e),
                  surface: Color(0xff1c2834),
                ),
              ),
              darkTheme: ThemeData.dark(),
              themeMode: mode,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Settings(onLanguage: () {}, onAbout: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggle = find.byType(Switch);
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
      final lightSwitch = tester.widget<Switch>(toggle);
      final trackLuminance = lightSwitch.inactiveTrackColor!.computeLuminance();
      expect(trackLuminance, greaterThan(0.65));
      expect(
        lightSwitch.inactiveThumbColor!.computeLuminance(),
        lessThan(trackLuminance),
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
