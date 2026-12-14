import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
import 'package:trelza_peekpub/core/platform.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';

class ExportLogsOption extends StatefulWidget {
  const ExportLogsOption({super.key, required this.exporter});

  final LogExporter exporter;

  @override
  State<ExportLogsOption> createState() => _ExportLogsOptionState();
}

class _ExportLogsOptionState extends State<ExportLogsOption> {
  var _exporting = false;

  Future<void> _save() async {
    if (_exporting) return;
    setState(() => _exporting = true);

    Uri? saved;
    final result = await widget.exporter.save(
      title: context.loc.exportLogs,
      onSaved: (uri) => saved = uri,
    );
    if (!mounted) return;
    setState(() => _exporting = false);

    final file = saved;
    if (isDesktop && file != null && file.scheme == 'file') {
      if (defaultTargetPlatform == TargetPlatform.linux) {
        context.showMessage(context.loc.savedLogsFallback);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.loc.logsExported),
          action: SnackBarAction(
            label: context.loc.shareLogs,
            onPressed: () => _share(file),
          ),
        ),
      );
      return;
    }
    final message = switch (result) {
      LogExportResult.saved => context.loc.logsExported,
      LogExportResult.cancelled => null,
      LogExportResult.empty => context.loc.noLogsToExport,
      LogExportResult.failed => context.loc.logExportFailed,
    };
    if (message != null) {
      context.showMessage(message);
    }
  }

  Future<void> _share(Uri file) async {
    if (!mounted) return;
    final logger = context.read<AppLogger?>();
    logger?.record(LogEvent.share, LogOutcome.started);
    try {
      final box = context.findRenderObject() as RenderBox;
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.toFilePath())],
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      );
      logger?.record(LogEvent.share, switch (result.status) {
        ShareResultStatus.success => LogOutcome.succeeded,
        ShareResultStatus.dismissed => LogOutcome.cancelled,
        ShareResultStatus.unavailable => LogOutcome.unknown,
      });
      if (result.status != ShareResultStatus.unavailable) return;
    } catch (_) {
      logger?.record(
        LogEvent.share,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
    }
    if (mounted) context.showMessage(context.loc.savedLogsFallback);
  }

  @override
  Widget build(BuildContext context) => SettingsOptions(
    icon: Symbols.data_alert_rounded,
    title: context.loc.exportLogs,
    showChevron: false,
    onTap: _exporting ? null : _save,
  );
}
