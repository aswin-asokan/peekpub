import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:trelza_peekpub/core/logging/log_store.dart';

LogStore createLogStore() => FileLogStore(() async {
  final support = await getApplicationSupportDirectory();
  return Directory.fromUri(support.uri.resolve('logs/'));
});

class FileLogStore implements LogStore {
  FileLogStore(this._getDirectory);

  final Future<Directory> Function() _getDirectory;
  Directory? _logs;

  Future<Directory> _directory() async {
    return _logs ??= await (await _getDirectory()).create(recursive: true);
  }

  Future<File> _file(String day) async {
    if (!logDayPattern.hasMatch(day)) throw ArgumentError('Invalid log day');
    final directory = await _directory();
    return File.fromUri(directory.uri.resolve('peekpub-$day.log'));
  }

  @override
  Future<List<String>> days() async {
    final directory = await _directory();
    final pattern = RegExp(r'^peekpub-(\d{4}-\d{2}-\d{2})\.log$');
    return [
      await for (final entry in directory.list(followLinks: false))
        if (entry is File)
          if (pattern.firstMatch(entry.uri.pathSegments.last) case final match?)
            match[1]!,
    ];
  }

  @override
  Future<void> append(String day, String line) async {
    final file = await _file(day);
    await file.writeAsString(line, mode: FileMode.append, flush: true);
  }

  @override
  Future<String> read(String day) async => (await _file(day)).readAsString();

  @override
  Future<void> delete(String day) async => (await _file(day)).delete();
}
