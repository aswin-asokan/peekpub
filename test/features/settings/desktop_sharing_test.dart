import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/app_metadata.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/export_logs_option.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

import '../favorites/fake_log_store.dart';

const _desktops = TargetPlatformVariant({
  TargetPlatform.linux,
  TargetPlatform.macOS,
  TargetPlatform.windows,
});
const _share = MethodChannel('dev.fluttercommunity.plus/share');

Widget _app(Widget home) => MaterialApp(
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: home,
);

void main() {
  testWidgets('unavailable share offers copying only on explicit action', (
    tester,
  ) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_share, (_) async => null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = call.arguments['text'] as String;
      }
      return null;
    });
    await tester.pumpWidget(_app(const Settings()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Share with Friends'));
    await tester.tap(find.text('Share with Friends'));
    await tester.pumpAndSettle();
    expect(copied, isNull);
    await tester.tap(find.text('Copy link'));
    await tester.pumpAndSettle();
    expect(copied, AppMetadata.releases);
  }, variant: _desktops);

  testWidgets(
    'export never shares automatically and Linux offers manual attachment',
    (tester) async {
      final shares = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_share, (
        call,
      ) async {
        shares.add(call);
        return 'shared';
      });
      await tester.pumpWidget(
        _app(Scaffold(body: ExportLogsOption(exporter: _Exporter()))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export logs'));
      await tester.pumpAndSettle();
      expect(shares, isEmpty);
      if (defaultTargetPlatform == TargetPlatform.linux) {
        expect(
          find.textContaining('attach the saved file manually'),
          findsOneWidget,
        );
        expect(find.text('Share logs'), findsNothing);
      } else {
        await tester.tap(find.text('Share logs'));
        await tester.pumpAndSettle();
        expect(shares.single.arguments['paths'], [_Exporter.file.toFilePath()]);
      }
    },
    variant: _desktops,
  );
}

class _Exporter extends LogExporter {
  _Exporter() : super(AppLogger(FakeLogStore()));
  static final file = Uri.parse('file:///tmp/peekpub%20logs.log');

  @override
  Future<LogExportResult> save({
    required String title,
    void Function(Uri)? onSaved,
  }) async {
    onSaved?.call(file);
    return LogExportResult.saved;
  }
}
