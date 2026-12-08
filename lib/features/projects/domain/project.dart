import 'package:pub_semver/pub_semver.dart';

enum DependencySource { pub, hosted, git, path, sdk, workspace, overridden }

final class ProjectDependency {
  ProjectDependency({
    required this.name,
    this.source = DependencySource.pub,
    this.constraint = '',
    this.current = '',
    this.dev = false,
    this.manual = false,
  });

  final String name;
  final DependencySource source;
  String constraint;
  String current;
  bool dev;
  final bool manual;

  factory ProjectDependency.fromJson(Map<String, dynamic> json) =>
      ProjectDependency(
        name: json['name'] as String,
        source: DependencySource.values.byName(json['source'] as String),
        constraint: json['constraint'] as String,
        current: json['current'] as String,
        dev: json['dev'] as bool,
        manual: json['manual'] as bool,
      );

  Map<String, Object> toJson() => {
    'name': name,
    'source': source.name,
    'constraint': constraint,
    'current': current,
    'dev': dev,
    'manual': manual,
  };
}

final class ProjectMember {
  ProjectMember({
    this.name = '',
    this.version = '',
    this.dartRequirement = '',
    this.flutterRequirement = '',
    this.dartVersion = '',
    this.flutterVersion = '',
    this.usesFlutter = false,
    List<ProjectDependency>? dependencies,
  }) : dependencies = dependencies ?? [];

  String name;
  String version;
  String dartRequirement;
  String flutterRequirement;
  String dartVersion;
  String flutterVersion;
  final bool usesFlutter;
  final List<ProjectDependency> dependencies;

  bool get isFlutter =>
      usesFlutter ||
      flutterRequirement.isNotEmpty ||
      flutterVersion.isNotEmpty ||
      dependencies.any(
        (entry) =>
            entry.name == 'flutter' && entry.source == DependencySource.sdk,
      );

  factory ProjectMember.fromJson(Map<String, dynamic> json) => ProjectMember(
    name: json['name'] as String,
    version: json['version'] as String,
    dartRequirement: json['dartRequirement'] as String,
    flutterRequirement: json['flutterRequirement'] as String,
    dartVersion: json['dartVersion'] as String,
    flutterVersion: json['flutterVersion'] as String,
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
    'dartRequirement': dartRequirement,
    'flutterRequirement': flutterRequirement,
    'dartVersion': dartVersion,
    'flutterVersion': flutterVersion,
    'usesFlutter': usesFlutter,
    'dependencies': dependencies.map((entry) => entry.toJson()).toList(),
  };
}

final class ProjectDraft {
  ProjectDraft({this.name = '', List<ProjectMember>? members})
    : members = members ?? [ProjectMember()];

  String name;
  final List<ProjectMember> members;

  factory ProjectDraft.fromJson(Map<String, dynamic> json) => ProjectDraft(
    name: json['name'] as String,
    members: (json['members'] as List)
        .map((entry) => ProjectMember.fromJson(entry as Map<String, dynamic>))
        .toList(),
  );

  Map<String, Object> toJson() => {
    'name': name,
    'members': members.map((entry) => entry.toJson()).toList(),
  };

  bool get isValid =>
      name.trim().isNotEmpty &&
      members.isNotEmpty &&
      members.map((member) => member.name).toSet().length == members.length &&
      members.every(
        (member) =>
            (members.length == 1 || member.name.isNotEmpty) &&
            [
              member.version,
              member.dartVersion,
              member.flutterVersion,
            ].every(validVersion) &&
            [
              member.dartRequirement,
              member.flutterRequirement,
            ].every(validConstraint) &&
            member.dependencies.every(
              (entry) =>
                  validVersion(entry.current) &&
                  validConstraint(entry.constraint),
            ),
      );

  Set<String> get publicPackages => {
    for (final member in members)
      for (final dependency in member.dependencies)
        if (dependency.source == DependencySource.pub) dependency.name,
  };
}

bool validVersion(String value) =>
    value.isEmpty ||
    (value.length <= 256 && _canParse(() => Version.parse(value)));

bool validConstraint(String value) =>
    value.isEmpty ||
    (value.length <= 256 && _canParse(() => VersionConstraint.parse(value)));

bool _canParse(void Function() parse) {
  try {
    parse();
    return true;
  } on FormatException {
    return false;
  }
}
