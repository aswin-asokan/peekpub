class PackageInfo {
  const PackageInfo({
    required this.name,
    required this.latestVersion,
    this.description,
    this.publishedAt,
    this.isDiscontinued = false,
  });

  final String name;
  final String latestVersion;
  final String? description;
  final DateTime? publishedAt;
  final bool isDiscontinued;
}
