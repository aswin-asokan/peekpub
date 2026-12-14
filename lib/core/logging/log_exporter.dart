import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';

enum LogExportResult { saved, cancelled, empty, failed }

class LogExporter {
  const LogExporter(this._logger);

  final AppLogger _logger;

  Future<LogExportResult> save({
    required String title,
    void Function(Uri)? onSaved,
  }) async {
    try {
      final contents = await _logger.snapshot();
      if (contents.isEmpty) return LogExportResult.empty;
      final day = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      final destination = await FilePicker.saveFile(
        fileName: 'peekpub-logs-$day.log',
        bytes: utf8.encode(contents),
        mimeType: 'text/plain',
        dialogTitle: title,
      );
      _logger.record(
        LogEvent.export,
        destination == null ? LogOutcome.cancelled : LogOutcome.succeeded,
      );
      if (destination != null) onSaved?.call(destination);
      return destination == null
          ? LogExportResult.cancelled
          : LogExportResult.saved;
    } catch (_) {
      _logger.record(
        LogEvent.export,
        LogOutcome.failed,
        failure: LogFailure.storage,
      );
      return LogExportResult.failed;
    }
  }
}
