import 'package:trelza_peekpub/features/home/domain/package_info.dart';

abstract interface class PackageRepository {
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    required int page,
  });
}

sealed class PackageListResult {
  const PackageListResult();
}

final class PackageListPage extends PackageListResult {
  PackageListPage({
    required Iterable<PackageInfo> packages,
    required this.hasMore,
  }) : packages = List.unmodifiable(packages);

  final List<PackageInfo> packages;
  final bool hasMore;
}

final class PackageListFailure extends PackageListResult {
  const PackageListFailure(this.message);

  final String message;
}
