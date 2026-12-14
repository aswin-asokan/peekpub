import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/appearance_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/data_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/help_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

import '../favorites/fake_log_store.dart';
import '../platform_variants.dart';

void main() {
  testWidgets(
    'Settings shows Appearance and Data & Backup in the right pane across widths',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final logger = AppLogger(FakeLogStore());
      final themeCubit = ThemeCubit(preferences, logger);
      addTearDown(themeCubit.close);

      final router = createAppRouter(initialLocation: '/settings');
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [RepositoryProvider<AppLogger>.value(value: logger)],
          child: BlocProvider.value(
            value: themeCubit,
            child: MaterialApp.router(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final settings = find.byType(Settings);
      expect(find.text('Select a setting to view it here.'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Data & Backup'), findsOneWidget);
      expect(find.text('Help'), findsOneWidget);
      expect(
        find.descendant(
          of: settings,
          matching: find.byIcon(Symbols.chevron_right_rounded),
        ),
        findsNWidgets(3),
      );

      await tester.tap(
        find.descendant(of: settings, matching: find.text('Appearance')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppearanceSettingsPage), findsOneWidget);
      expect(find.text('Dark mode'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpAndSettle();
      expect(settings, findsNothing);
      expect(find.byType(AppearanceSettingsPage), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(1200, 800));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: settings, matching: find.text('Data & Backup')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DataSettingsPage), findsOneWidget);
      expect(find.text('Export logs'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DataSettingsPage),
          matching: find.byIcon(Symbols.chevron_right_rounded),
        ),
        findsNothing,
      );

      await tester.tap(
        find.descendant(of: settings, matching: find.text('Help')),
      );
      await tester.pumpAndSettle();
      final helpPage = find.byType(HelpSettingsPage);
      expect(helpPage, findsOneWidget);
      expect(
        find.descendant(of: helpPage, matching: find.text('Browse & search')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: helpPage, matching: find.text('Package details')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: helpPage, matching: find.text('Favorites')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: helpPage, matching: find.text('Projects')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: helpPage, matching: find.text('Settings & data')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: helpPage, matching: find.text('Adding & viewing')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: helpPage,
          matching: find.text('What the tags mean'),
        ),
        findsNWidgets(2),
      );

      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpAndSettle();
      expect(settings, findsNothing);
      expect(find.byType(HelpSettingsPage), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(1200, 800));
      await tester.pumpAndSettle();

      final left = tester.getRect(settings);
      final right = tester.getRect(helpPage);
      ScaffoldMessenger.of(tester.element(settings)).showSnackBar(
        const SnackBar(
          content: Text('List message'),
          duration: Duration(seconds: 2),
        ),
      );
      ScaffoldMessenger.of(tester.element(helpPage)).showSnackBar(
        const SnackBar(
          content: Text('Detail message'),
          duration: Duration(seconds: 5),
        ),
      );
      await tester.pumpAndSettle();

      void expectInPane(String message, Rect pane) {
        final bar = tester.getRect(find.widgetWithText(SnackBar, message));
        expect(bar.left, pane.left);
        expect(bar.right, pane.right);
        expect(bar.bottom, pane.bottom);
      }

      expectInPane('List message', left);
      expectInPane('Detail message', right);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Select a setting to view it here.'), findsOneWidget);
      expectInPane('List message', left);
      expectInPane('Detail message', right);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('List message'), findsNothing);
      expectInPane('Detail message', right);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    },
    variant: mobileAndDesktop,
  );
}
