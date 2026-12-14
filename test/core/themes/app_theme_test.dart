import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/core/themes/status_colors.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/search_filter_chips.dart';

void expectContrast(Color foreground, Color background) {
  final a = Color.alphaBlend(foreground, background).computeLuminance();
  final b = background.computeLuminance();
  expect(
    (max(a, b) + .05) / (min(a, b) + .05),
    greaterThanOrEqualTo(4.5),
    reason: '$foreground on $background',
  );
}

void main() {
  for (final (palette, theme) in [
    ('brand', lightmode),
    ('brand', darkmode),
    (
      'dynamic',
      buildLightTheme(
        dynamicScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
    ),
    (
      'dynamic',
      buildDarkTheme(
        dynamicScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
    ),
  ]) {
    testWidgets(
      'Rendered $palette ${theme.brightness} chip and badge contrast',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: [
                  SearchFilterChips(
                    labels: const {0: 'Selected', 1: 'Other'},
                    selected: 0,
                    onSelected: (_) {},
                  ),
                  const MetadataBadge('v1.2.3'),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      },
    );
    test(
      'Readable $palette ${theme.brightness} surfaces and status labels',
      () {
        final colors = theme.colorScheme;
        final status = theme.extension<StatusColors>()!;
        for (final pair in [
          status.good,
          status.low,
          status.moderate,
          status.update,
        ]) {
          expectContrast(pair.foreground, pair.background);
        }
        expectContrast(colors.onSurface, theme.scaffoldBackgroundColor);
        expectContrast(
          theme.textTheme.bodySmall!.color!,
          theme.cardTheme.color!,
        );
        expectContrast(colors.onSurface, colors.surfaceContainerHigh);
        expectContrast(colors.onSecondaryContainer, colors.secondaryContainer);
        expectContrast(colors.onPrimary, colors.primary);
        expectContrast(colors.onErrorContainer, colors.errorContainer);
        expectContrast(
          theme.snackBarTheme.contentTextStyle!.color!,
          theme.snackBarTheme.backgroundColor!,
        );
      },
    );

    testWidgets(
      'AppBar keeps surface color when scrolled under in $palette ${theme.brightness}',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Title')),
              body: ListView.builder(
                itemCount: 40,
                itemBuilder: (_, index) =>
                    SizedBox(height: 60, child: Text('Item $index')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        Material appBarMaterial() => tester.widget<Material>(
          find
              .descendant(
                of: find.byType(AppBar),
                matching: find.byType(Material),
              )
              .first,
        );

        expect(appBarMaterial().color, theme.colorScheme.surface);
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(appBarMaterial().color, theme.colorScheme.surface);
      },
    );
  }
}
