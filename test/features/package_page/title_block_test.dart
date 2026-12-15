import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/link_button.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/title_block.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  for (final link in [
    null,
    '',
    'ftp://example.com',
    'https:///repository',
    'https://user@github.com/project',
  ]) {
    testWidgets(
      'missing or invalid repository stays visible and disabled ($link)',
      (tester) async {
        await tester.pumpWidget(_title(repository: link));
        final source = _button('Repository');
        expect(tester.widget<FilledButton>(source).onPressed, isNull);
        expect(
          tester.getTopLeft(source).dx,
          tester.getTopLeft(_button('Pub.dev')).dx,
        );
        expect(
          tester.getTopRight(source).dx,
          tester.getTopRight(_button('Docs')).dx,
        );
        expect(find.byType(LinkButton), findsNWidgets(3));
      },
    );
  }

  for (final (host, label) in [
    ('github.com', 'GitHub'),
    ('www.gitlab.com', 'GitLab'),
    ('bitbucket.org', 'Bitbucket'),
    ('github.com.example.org', 'Repository'),
  ]) {
    testWidgets('labels and opens $host', (tester) async {
      final calls = <Uri>[];
      final url = 'https://$host/user/project';
      await tester.pumpWidget(
        _title(repository: url, homepage: '$url/', calls: calls),
      );
      expect(find.byType(LinkButton), findsNWidgets(3));
      await tester.tap(_button(label));
      expect(calls, [Uri.parse(url)]);
    });
  }

  testWidgets(
    'homepage replaces an unusable repository and invalid docs are disabled',
    (tester) async {
      final calls = <Uri>[];
      await tester.pumpWidget(
        _title(
          repository: 'file:///project',
          homepage: 'https://example.com',
          docs: '',
          calls: calls,
        ),
      );
      expect(tester.widget<FilledButton>(_button('Docs')).onPressed, isNull);
      expect(find.byType(LinkButton), findsNWidgets(3));
      await tester.tap(_button('Homepage'));
      expect(calls, [Uri.parse('https://example.com')]);
    },
  );

  testWidgets('distinct links form matching rows and fit large text', (
    tester,
  ) async {
    final calls = <Uri>[];
    const repo = 'https://github.com/user/repo';
    const homepage = 'https://example.org';
    await tester.pumpWidget(
      _title(repository: repo, homepage: homepage, calls: calls),
    );
    expect(find.byType(LinkButton), findsNWidgets(4));
    expect(
      tester.getSize(_button('GitHub')),
      tester.getSize(_button('Pub.dev')),
    );
    expect(
      tester.getTopLeft(_button('Homepage')).dx,
      tester.getTopLeft(_button('Docs')).dx,
    );
    expect(
      tester.getTopLeft(_button('GitHub')).dy,
      tester.getTopLeft(_button('Homepage')).dy,
    );
    for (final label in ['Pub.dev', 'Docs', 'GitHub', 'Homepage']) {
      await tester.tap(_button(label));
    }
    expect(calls.map((uri) => uri.toString()), [
      'https://pub.dev/packages/example',
      'https://pub.dev/documentation/example/latest/',
      repo,
      homepage,
    ]);
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(find.byType(LinkButton), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an error when the browser cannot launch', (tester) async {
    final calls = <Uri>[];
    const link = 'https://example.com/repository';
    await tester.pumpWidget(
      _title(repository: link, calls: calls, success: false),
    );
    await tester.tap(_button('Repository'));
    await tester.pumpAndSettle();
    expect(calls, [Uri.parse(link)]);
    expect(find.text('Could not open the link.'), findsOneWidget);
  });
}

Finder _button(String label) => find.widgetWithText(FilledButton, label);

Widget _title({
  String? repository,
  String? homepage,
  List<Uri>? calls,
  bool success = true,
  String docs = 'https://pub.dev/documentation/example/latest/',
}) {
  return MaterialApp(
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: TitleBlock(
        title: 'Package',
        version: '1.2.3',
        pubdevLink: 'https://pub.dev/packages/example',
        documentationLink: docs,
        repositoryLink: repository,
        homepageLink: homepage,
        launchLink: (uri) async {
          calls?.add(uri);
          return success;
        },
      ),
    ),
  );
}
