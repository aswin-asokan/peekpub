import 'package:trelza_peekpub/shared/package_release.dart';

class PackageDetails {
  PackageDetails({
    required this.pubDevLink,
    required this.documentationLink,
    this.repositoryLink,
    this.homepageLink,
    this.version,
    this.stableRelease,
    this.description,
    this.isDiscontinued,
    this.publishedAt,
    this.sdkVersion,
    this.flutterVersion,
    required Iterable<String> platforms,
  }) : platforms = List.unmodifiable(platforms);

  final String pubDevLink;
  final String documentationLink;
  final String? repositoryLink;
  final String? homepageLink;
  final String? version;
  final StableReleaseSnapshot? stableRelease;
  final String? description;
  final bool? isDiscontinued;
  final DateTime? publishedAt;
  final String? sdkVersion;
  final String? flutterVersion;
  final List<String> platforms;
}
