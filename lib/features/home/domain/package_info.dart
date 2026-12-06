class PackageInfo {
  const PackageInfo({
    required this.name,
    required this.latestVersion,
    this.description,
  });

  final String name;
  final String latestVersion;
  final String? description;
}
