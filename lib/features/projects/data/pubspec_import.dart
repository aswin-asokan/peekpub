import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:yaml/yaml.dart';

final class PubspecImportException implements Exception {
  const PubspecImportException(this.fileName);

  final String fileName;
}

const _maxFileBytes = 1024 * 1024;

Future<ProjectDraft?> pickPubspecs(String title) async {
  final files = await FilePicker.pickFiles(
    dialogTitle: title,
    type: FileType.custom,
    allowedExtensions: ['yaml'],
  );
  if (files.isEmpty) return null;
  final manifests = <(String, String)>[];
  for (final file in files) {
    final baseName = file.name;
    try {
      if (baseName != 'pubspec.yaml' ||
          (file.lengthSync() ?? 0) > _maxFileBytes) {
        throw const FormatException();
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in file.readAsByteStream()) {
        if (chunk.length > _maxFileBytes - bytes.length) {
          throw const FormatException();
        }
        bytes.add(chunk);
      }
      manifests.add((baseName, utf8.decode(bytes.takeBytes())));
    } catch (_) {
      throw PubspecImportException(baseName);
    }
  }
  return parsePubspecs(manifests);
}

ProjectDraft parsePubspecs(List<(String, String)> manifests) {
  final records = <(String, Map)>[];
  final names = <String>{};
  for (final (label, source) in manifests) {
    try {
      final data = loadYaml(source);
      if (data is! Map ||
          data['name'] is! String ||
          !SavedPackage.isValidName(data['name'] as String)) {
        throw const FormatException();
      }
      final name = data['name'] as String;
      if (!names.add(name)) throw PubspecImportException(name);
      records.add((name, data));
    } on YamlException {
      throw PubspecImportException(label);
    } on FormatException {
      throw PubspecImportException(label);
    }
  }

  final workspaceNames = {
    for (final (name, data) in records)
      if (data['resolution'] == 'workspace' || data['workspace'] is List) name,
  };
  final workspaceOverrides = <String>{};
  for (final (name, data) in records) {
    if (workspaceNames.contains(name) && data['dependency_overrides'] is Map) {
      workspaceOverrides.addAll(
        (data['dependency_overrides'] as Map).keys.whereType<String>(),
      );
    }
  }

  final members = <ProjectMember>[];
  for (final (name, data) in records) {
    try {
      final environment = _mapping(data['environment']);
      final overrides = _mapping(data['dependency_overrides']);
      final dependencies = <ProjectDependency>[];
      for (final key in ['dependencies', 'dev_dependencies']) {
        for (final entry in _mapping(data[key]).entries) {
          final dependencyName = entry.key;
          if (dependencyName is! String ||
              !SavedPackage.isValidName(dependencyName)) {
            throw const FormatException();
          }
          final declared = entry.value;
          final workspaceMember = workspaceNames.contains(name);
          final source = overrides.containsKey(dependencyName)
              ? _source(overrides[dependencyName], dependencyName)
              : workspaceMember && workspaceOverrides.contains(dependencyName)
              ? DependencySource.overridden
              : workspaceMember && workspaceNames.contains(dependencyName)
              ? DependencySource.workspace
              : _source(declared, dependencyName);
          dependencies.add(
            ProjectDependency(
              name: dependencyName,
              source: source,
              version: _constraint(
                declared is Map ? declared['version'] : declared,
              ),
              dev: key == 'dev_dependencies',
            ),
          );
        }
      }
      members.add(
        ProjectMember(
          name: name,
          version: _text(data['version']),
          dartVersion: _constraint(environment['sdk']),
          flutterVersion: _constraint(environment['flutter']),
          usesFlutter: data['flutter'] is Map,
          dependencies: dependencies,
        ),
      );
    } on FormatException {
      throw PubspecImportException(name);
    }
  }
  final roots = records.where((entry) => entry.$2['workspace'] is List);
  return ProjectDraft(
    importedFromPubspec: true,
    name: members.length == 1
        ? members.single.name
        : roots.firstOrNull?.$1 ?? '',
    members: members,
  );
}

Map _mapping(Object? value) => switch (value) {
  null => const {},
  Map map => map,
  _ => throw const FormatException(),
};

String _text(Object? value) => switch (value) {
  null => '',
  String text => text.trim(),
  num number => number.toString(),
  _ => throw const FormatException(),
};

String _constraint(Object? value) {
  final valueText = _text(value);
  if (!validConstraint(valueText)) throw const FormatException();
  return valueText;
}

DependencySource _source(Object? value, String package) {
  if (value is! Map) return DependencySource.pub;
  if (value.containsKey('git')) return DependencySource.git;
  if (value.containsKey('path')) return DependencySource.path;
  if (value.containsKey('sdk')) return DependencySource.sdk;
  if (value.keys.any((key) => key != 'hosted' && key != 'version')) {
    return DependencySource.overridden;
  }
  final hosted = value['hosted'];
  final url = hosted is Map ? hosted['url'] : hosted;
  final alias =
      hosted is Map && hosted['name'] != null && hosted['name'] != package;
  if (alias ||
      (url != null && url != 'https://pub.dev' && url != 'https://pub.dev/')) {
    return DependencySource.hosted;
  }
  return DependencySource.pub;
}

enum PubspecImportStatus { succeeded, cancelled, invalid, unavailable }

typedef PubspecImportResult = ({
  PubspecImportStatus status,
  ProjectDraft? draft,
  String? fileName,
});

Future<PubspecImportResult> importPubspecs(
  String title, {
  required AppLogger? logger,
  Future<ProjectDraft?> Function(String) pick = pickPubspecs,
}) async {
  logger?.record(LogEvent.projectImport, LogOutcome.started);
  try {
    final draft = await pick(title);
    logger?.record(
      LogEvent.projectImport,
      draft == null ? LogOutcome.cancelled : LogOutcome.succeeded,
    );
    return (
      status: draft == null
          ? PubspecImportStatus.cancelled
          : PubspecImportStatus.succeeded,
      draft: draft,
      fileName: null,
    );
  } on PubspecImportException catch (e) {
    logger?.record(
      LogEvent.projectImport,
      LogOutcome.failed,
      failure: LogFailure.invalidInput,
    );
    return (
      status: PubspecImportStatus.invalid,
      draft: null,
      fileName: e.fileName,
    );
  } catch (_) {
    logger?.record(
      LogEvent.projectImport,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    return (
      status: PubspecImportStatus.unavailable,
      draft: null,
      fileName: null,
    );
  }
}
