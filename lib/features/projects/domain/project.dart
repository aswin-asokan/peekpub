import 'dart:convert';
import 'dart:typed_data';

import 'package:pub_semver/pub_semver.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

enum DependencySource { pub, hosted, git, path, sdk, workspace, overridden }

final class ProjectDependency {
  ProjectDependency({
    required this.name,
    this.source = DependencySource.pub,
    this.version = '',
    this.dev = false,
    this.manual = false,
  });

  final String name;
  final DependencySource source;
  String version;
  bool dev;
  final bool manual;

  bool canMarkUpdated(String? latest) {
    if (source != DependencySource.pub) return false;
    return version.isEmpty
        ? parsePubVersion(latest) != null
        : projectVersionHasUpdate(version, latest) == true;
  }

  factory ProjectDependency.fromJson(Map<String, dynamic> json) =>
      ProjectDependency(
        name: json['name'] as String,
        source: DependencySource.values.byName(json['source'] as String),
        version:
            json['version'] as String? ??
            _savedVersion(json, 'current', 'constraint'),
        dev: json['dev'] as bool,
        manual: json['manual'] as bool,
      );

  Map<String, Object> toJson() => {
    'name': name,
    'source': source.name,
    'version': version,
    'dev': dev,
    'manual': manual,
  };
}

final class ProjectMember {
  ProjectMember({
    this.name = '',
    this.version = '',
    this.dartVersion = '',
    this.flutterVersion = '',
    this.usesFlutter = false,
    this.inWorkspace = false,
    this.workspaceOverrides = const [],
    List<ProjectDependency>? dependencies,
  }) : dependencies = dependencies ?? [];

  String name;
  String version;
  String dartVersion;
  String flutterVersion;
  final bool usesFlutter;
  final bool inWorkspace;
  final List<String> workspaceOverrides;

  Iterable<ProjectDependency> get visibleDependencies =>
      dependencies.where((entry) => entry.source != DependencySource.sdk);

  final List<ProjectDependency> dependencies;

  bool get isFlutter =>
      usesFlutter ||
      flutterVersion.isNotEmpty ||
      dependencies.any(
        (entry) =>
            entry.name == 'flutter' && entry.source == DependencySource.sdk,
      );

  factory ProjectMember.fromJson(Map<String, dynamic> json) => ProjectMember(
    name: json['name'] as String,
    version: json['version'] as String,
    dartVersion: _savedVersion(json, 'dartVersion', 'dartRequirement'),
    flutterVersion: _savedVersion(json, 'flutterVersion', 'flutterRequirement'),
    usesFlutter: json['usesFlutter'] as bool,
    inWorkspace: json['inWorkspace'] as bool? ?? false,
    workspaceOverrides:
        (json['workspaceOverrides'] as List?)?.cast<String>() ?? const [],
    dependencies: (json['dependencies'] as List)
        .map(
          (entry) => ProjectDependency.fromJson(entry as Map<String, dynamic>),
        )
        .toList(),
  );

  Map<String, Object> toJson() => {
    'name': name,
    'version': version,
    'dartVersion': dartVersion,
    'flutterVersion': flutterVersion,
    'usesFlutter': usesFlutter,
    if (inWorkspace) 'inWorkspace': true,
    if (workspaceOverrides.isNotEmpty) 'workspaceOverrides': workspaceOverrides,
    'dependencies': dependencies.map((entry) => entry.toJson()).toList(),
  };
}

const projectIconSize = 96;

// Older snapshots have no icon. Ignore malformed or oversized backup thumbnails.
Uint8List? _readIcon(Object? value) {
  if (value is! String || value.length > 65536) return null;
  try {
    final bytes = base64Decode(value);
    if (bytes.length < 24) return null;
    final data = ByteData.sublistView(bytes);
    if (data.getUint32(0) != 0x89504e47 ||
        data.getUint32(4) != 0x0d0a1a0a ||
        data.getUint32(12) != 0x49484452 ||
        data.getUint32(16) > projectIconSize ||
        data.getUint32(20) > projectIconSize) {
      return null;
    }
    return bytes;
  } on FormatException {
    return null;
  }
}

final class ProjectDraft {
  ProjectDraft({
    this.name = '',
    this.description = '',
    List<ProjectMember>? members,
    this.importedFromPubspec = false,
    this.iconPng,
    bool? isMonorepo,
  }) : isMonorepo = isMonorepo ?? (members?.length ?? 0) > 1,
       members = members ?? [ProjectMember()];

  String name;
  String description;
  Uint8List? iconPng;
  final List<ProjectMember> members;
  final bool importedFromPubspec;
  final bool isMonorepo;

  factory ProjectDraft.fromJson(Map<String, dynamic> json) {
    final members = (json['members'] as List)
        .map((entry) => ProjectMember.fromJson(entry as Map<String, dynamic>))
        .toList();
    return ProjectDraft(
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      members: members,
      iconPng: _readIcon(json['iconPng']),
      isMonorepo: json['isMonorepo'] as bool?,
      importedFromPubspec:
          json['importedFromPubspec'] as bool? ??
          (members.length > 1 ||
              members.any((member) => member.name.isNotEmpty)),
    );
  }

  Map<String, Object> toJson() => {
    'name': name,
    if (description.isNotEmpty) 'description': description,
    'importedFromPubspec': importedFromPubspec,
    if (iconPng case final icon?) 'iconPng': base64Encode(icon),
    'isMonorepo': isMonorepo,
    'members': members.map((entry) => entry.toJson()).toList(),
  };

  /// Builds an editable copy, keeping manual entries absent from the import.
  ({ProjectDraft draft, List<String> replaced}) mergeReimport(
    ProjectDraft imported,
  ) {
    final incoming = {
      for (final member in imported.members)
        member.name: ProjectMember.fromJson(member.toJson()),
    };
    final replaced = <String>[];
    final merged = <ProjectMember>[];
    for (final previous in members) {
      final next = incoming.remove(previous.name);
      if (next == null) {
        if (isMonorepo) {
          merged.add(ProjectMember.fromJson(previous.toJson()));
        } else if (previous.name.isNotEmpty) {
          replaced.add(previous.name);
        }
        continue;
      }
      merged.add(next);
      if (next.dartVersion != previous.dartVersion ||
          next.flutterVersion != previous.flutterVersion ||
          next.version != previous.version) {
        replaced.add(previous.name);
      }
      for (final dependency in previous.dependencies) {
        final match = next.dependencies
            .where(
              (entry) =>
                  entry.name == dependency.name && entry.dev == dependency.dev,
            )
            .firstOrNull;
        if (dependency.manual && match == null) {
          next.dependencies.add(
            ProjectDependency.fromJson(dependency.toJson()),
          );
        } else if (match == null ||
            match.version != dependency.version ||
            match.source != dependency.source) {
          replaced.add('${previous.name} · ${dependency.name}');
        }
      }
    }
    merged.addAll(incoming.values);
    replaced.addAll(incoming.keys);
    final draft = ProjectDraft(
      name: name,
      description: description.isNotEmpty ? description : imported.description,
      members: merged,
      iconPng: iconPng,
      isMonorepo: isMonorepo,
      importedFromPubspec: true,
    );
    if (replaced.isEmpty) replaced.add(draft.name);
    return (draft: draft, replaced: replaced);
  }

  bool get isValid =>
      name.trim().isNotEmpty &&
      members.isNotEmpty &&
      (isMonorepo || members.length == 1) &&
      members.map((member) => member.name).toSet().length == members.length &&
      members.every(
        (member) =>
            (!isMonorepo ||
                (member.name.trim().isNotEmpty &&
                    member.name == member.name.trim())) &&
            validVersion(member.version) &&
            [
              member.dartVersion,
              member.flutterVersion,
            ].every(validConstraint) &&
            member.dependencies.every(
              (entry) => validConstraint(entry.version),
            ),
      );

  Set<String> get publicPackages => {
    for (final member in members)
      for (final dependency in member.dependencies)
        if (dependency.source == DependencySource.pub) dependency.name,
  };
}

String _savedVersion(
  Map<String, dynamic> json,
  String versionKey,
  String rangeKey,
) {
  final exact = json[versionKey] as String? ?? '';
  return exact.isNotEmpty ? exact : json[rangeKey] as String? ?? '';
}

bool validVersion(String value) =>
    value.isEmpty ||
    (value.length <= 256 && _canParse(() => Version.parse(value)));

bool validConstraint(String value) =>
    value.isEmpty ||
    (value.length <= 256 && _canParse(() => VersionConstraint.parse(value)));

bool? projectVersionHasUpdate(String version, String? latest) {
  final release = parsePubVersion(latest);
  if (version.isEmpty || release == null || !validConstraint(version)) {
    return null;
  }
  return VersionConstraint.parse(version).allowsAny(VersionRange(max: release));
}

bool _canParse(void Function() parse) {
  try {
    parse();
    return true;
  } on FormatException {
    return false;
  }
}
