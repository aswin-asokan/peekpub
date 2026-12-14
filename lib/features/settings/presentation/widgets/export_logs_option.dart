import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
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

    final result = await widget.exporter.save(title: context.loc.exportLogs);
    if (!mounted) return;
    setState(() => _exporting = false);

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

  @override
  Widget build(BuildContext context) => SettingsOptions(
    icon: Symbols.data_alert_rounded,
    title: context.loc.exportLogs,
    showChevron: false,
    onTap: _exporting ? null : _save,
  );
}
