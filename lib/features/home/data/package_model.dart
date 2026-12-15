import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

PackageInfo parsePackageInfo(Map<String, dynamic> json) {
  final latest = json['latest'] as Map<String, dynamic>?;
  final pubspec = latest?['pubspec'] as Map<String, dynamic>?;
  return PackageInfo(
    name: json['name'] as String? ?? 'Unknown Package',
    latestVersion: latest?['version'] as String?,
    description: switch (pubspec?['description']) {
      String description => description,
      _ => null,
    },
    publishedAt: parsePackagePublication(latest?['published']),
    isDiscontinued: json['isDiscontinued'] == true,
  );
}
