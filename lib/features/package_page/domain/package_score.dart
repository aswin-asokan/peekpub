typedef FetchPackageScore = Future<PackageScore?> Function(
  String name, {
  bool refresh,
});

typedef PackageScore = ({
  int? downloads,
  int? likes,
  int? points,
  int? maxPoints,
});
