class PackageDetails {
  PackageDetails({
    required this.pubDevLink,
    required this.documentationLink,
    this.githubLink,
    this.version,
    this.description,
    this.isDiscontinued,
    required this.publishedDate,
    this.sdkVersion,
    this.flutterVersion,
    required Iterable<String> platforms,
  }) : platforms = List.unmodifiable(platforms);

  final String pubDevLink;
  final String documentationLink;
  final String? githubLink;
  final String? version;
  final String? description;
  final bool? isDiscontinued;
  final String publishedDate;
  final String? sdkVersion;
  final String? flutterVersion;
  final List<String> platforms;
}
