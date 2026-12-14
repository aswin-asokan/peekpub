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
    List<ProjectDependency>? dependencies,
  }) : dependencies = dependencies ?? [];

  String name;
  String version;
  String dartVersion;
  String flutterVersion;
  final bool usesFlutter;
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
    'dependencies': dependencies.map((entry) => entry.toJson()).toList(),
  };
}

final class ProjectDraft {
  ProjectDraft({
    this.name = '',
    List<ProjectMember>? members,
    this.importedFromPubspec = false,
  }) : members = members ?? [ProjectMember()];

  String name;
  final List<ProjectMember> members;
  final bool importedFromPubspec;

  factory ProjectDraft.fromJson(Map<String, dynamic> json) {
    final members = (json['members'] as List)
        .map((entry) => ProjectMember.fromJson(entry as Map<String, dynamic>))
        .toList();
    return ProjectDraft(
      name: json['name'] as String,
      members: members,
      importedFromPubspec:
          json['importedFromPubspec'] as bool? ??
          (members.length > 1 ||
              members.any((member) => member.name.isNotEmpty)),
    );
  }

  Map<String, Object> toJson() => {
    'name': name,
    'importedFromPubspec': importedFromPubspec,
    'members': members.map((entry) => entry.toJson()).toList(),
  };

  /// Builds an editable copy, keeping manual entries absent from the import.
  ({ProjectDraft draft, List<String> replaced}) mergeReimport(
    ProjectDraft imported,
  ) {
    final draft = ProjectDraft.fromJson(imported.toJson());
    final replaced = <String>[];
    draft.name = name;
    for (final previous in members) {
      final next = draft.members
          .where((member) => member.name == previous.name)
          .firstOrNull;
      if (next == null) {
        if (previous.name.isNotEmpty) replaced.add(previous.name);
        continue;
      }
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
    if (replaced.isEmpty) replaced.add(draft.name);
    return (draft: draft, replaced: replaced);
  }

  bool get isValid =>
      name.trim().isNotEmpty &&
      members.isNotEmpty &&
      members.map((member) => member.name).toSet().length == members.length &&
      members.every(
        (member) =>
            (members.length == 1 || member.name.isNotEmpty) &&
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
