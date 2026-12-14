import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';
import 'package:trelza_peekpub/shared/widgets/package_update.dart';

void main() {
  testWidgets(
    'card and update actions remain independent and expose disabled state',
    (tester) async {
      var opened = 0;
      var marked = 0;
      Widget card(bool enabled) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OutlinedCard(
            borderColor: Colors.grey,
            onTap: () => opened++,
            children: [
              const Text('example'),
              PackageUpdateFooter(
                dateLabel: null,
                showAction: true,
                onMarkUpdated: enabled ? () => marked++ : null,
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(card(true));
      await tester.pumpAndSettle();
      final action = find.byType(OutlinedButton);
      await tester.tap(action);
      expect((opened, marked), (0, 1));
      await tester.tap(find.text('example'));
      expect((opened, marked), (1, 1));
      await tester.pumpWidget(card(false));
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(action).onPressed, isNull);
      expect(
        find.bySemanticsLabel(
          lookupAppLocalizations(const Locale('en')).markPackageUpdated,
        ),
        findsOneWidget,
      );
    },
  );
}
