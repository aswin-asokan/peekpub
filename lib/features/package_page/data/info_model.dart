import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

PackageDetails parsePackageDetails(
  String packageName,
  Map<String, dynamic> json, {
  required DateTime checkedAt,
}) {
  final latest = json['latest'] as Map<String, dynamic>;
  final pubspec = latest['pubspec'] as Map<String, dynamic>?;
  final environment = pubspec?['environment'] as Map<String, dynamic>?;
  final platforms =
      pubspec?['flutter']?['plugin']?['platforms'] as Map<String, dynamic>?;

  return PackageDetails(
    pubDevLink: _packageUrl(['packages', packageName]),
    documentationLink: _packageUrl([
      'documentation',
      packageName,
      'latest',
      '',
    ]),
    repositoryLink: _link(pubspec?['repository']),
    homepageLink: _link(pubspec?['homepage']),
    version: latest['version'] as String?,
    stableRelease: _stableReleaseSnapshot(json, checkedAt),
    description: pubspec?['description'] as String?,
    isDiscontinued: switch (json['isDiscontinued']) {
      final bool value => value,
      _ => null,
    },
    publishedAt: parsePackagePublication(latest['published']),
    sdkVersion: environment?['sdk'] as String?,
    flutterVersion: environment?['flutter'] as String?,
    platforms: platforms?.keys ?? const [],
  );
}

String? _link(Object? value) => value is String ? value.trim() : null;

StableReleaseSnapshot? _stableReleaseSnapshot(
  Map<String, dynamic> json,
  DateTime checkedAt,
) {
  try {
    final version = parseLatestStableRelease(json);
    return (
      version: version,
      checkedAt: checkedAt,
      publishedAt: stableReleasePublication(json, version),
      discontinued: parsePackageDiscontinued(json),
    );
  } on FormatException {
    return null;
  }
}

bool? parsePackageDiscontinued(Map<String, dynamic> json) =>
    switch (json['isDiscontinued']) {
      null => false,
      final bool value => value,
      _ => null,
    };

String _packageUrl(List<String> pathSegments) => Uri(
  scheme: 'https',
  host: 'pub.dev',
  pathSegments: pathSegments,
).toString();

String? parseLatestStableRelease(Map<String, dynamic> json) {
  final latest = json['latest'];
  if (latest is! Map ||
      latest['version'] is! String ||
      parsePubVersion(latest['version'] as String) == null) {
    throw const FormatException('Missing package release metadata');
  }

  var best = _stableVersion(latest);
  final versions = json['versions'];
  if (versions is! List) {
    if (best != null) return best;
    throw const FormatException('Missing package version history');
  }
  for (final entry in versions) {
    if (entry is! Map) continue;
    final version = _stableVersion(entry);
    if (version != null && (best == null || isNewerPubVersion(version, best))) {
      best = version;
    }
  }
  return best;
}

String? _stableVersion(Map<dynamic, dynamic> entry) {
  final value = entry['version'];
  if (value is! String || entry['retracted'] == true) return null;
  final version = parsePubVersion(value);
  return version != null && !version.isPreRelease ? value : null;
}

DateTime? stableReleasePublication(Map<String, dynamic> json, String? version) {
  if (version == null) return null;
  final latest = json['latest'];
  if (latest is Map && latest['version'] == version) {
    final date = parsePackagePublication(latest['published']);
    if (date != null) return date;
  }
  final versions = json['versions'];
  if (versions is List) {
    for (final entry in versions.whereType<Map>()) {
      if (entry['version'] == version && entry['retracted'] != true) {
        final date = parsePackagePublication(entry['published']);
        if (date != null) return date;
      }
    }
  }
  return null;
}
