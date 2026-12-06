import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';

PackageDetails parsePackageDetails(
  String packageName,
  Map<String, dynamic> json,
) {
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
    githubLink: pubspec?['repository'] as String?,
    version: latest['version'] as String?,
    description: pubspec?['description'] as String?,
    isDiscontinued: json['isDiscontinued'] as bool?,
    publishedDate: latest['published'] as String? ?? '',
    sdkVersion: environment?['sdk'] as String?,
    flutterVersion: environment?['flutter'] as String?,
    platforms: platforms?.keys ?? const [],
  );
}

String _packageUrl(List<String> pathSegments) => Uri(
  scheme: 'https',
  host: 'pub.dev',
  pathSegments: pathSegments,
).toString();
