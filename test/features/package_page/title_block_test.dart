import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/title_block.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  for (final link in [null, 'ftp://example.com', 'https:///repository']) {
    testWidgets('rejects invalid or missing repository URL ($link)', (
      tester,
    ) async {
      final calls = <Uri>[];
      await tester.pumpWidget(
        _title(link, (url) async {
          calls.add(url);
          return true;
        }),
      );

      await tester.tap(find.text('GitHub'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(
        find.text('GitHub link is not available for this package.'),
        findsOneWidget,
      );
    });
  }

  testWidgets(
    'launches a valid repository link once and shows launcher failure',
    (tester) async {
      final calls = <Uri>[];
      const link = 'https://example.com/repository';
      await tester.pumpWidget(
        _title(link, (url) async {
          calls.add(url);
          return false;
        }),
      );

      await tester.tap(find.text('GitHub'));
      await tester.pumpAndSettle();
      expect(calls, [Uri.parse(link)]);
      expect(
        find.text('GitHub link is not available for this package.'),
        findsOneWidget,
      );
    },
  );
}

Widget _title(String? link, Future<bool> Function(Uri) launch) {
  return MaterialApp(
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: TitleBlock(
        title: 'Package',
        version: '1.2.3',
        pubdevLink: 'https://pub.dev/packages/example',
        documentationLink: 'https://pub.dev/documentation/example/latest/',
        githubLink: link,
        launchLink: launch,
      ),
    ),
  );
}
