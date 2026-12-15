import 'dart:async';

import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';

abstract interface class PackageRepository {
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    PackageCategory? category = PackageCategory.latest,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  });
}

class PackageRequestCancellation {
  final _cancelled = Completer<void>();

  bool get isCancelled => _cancelled.isCompleted;
  Future<void> get whenCancelled => _cancelled.future;

  void cancel() {
    if (!isCancelled) _cancelled.complete();
  }
}

sealed class PackageListResult {
  const PackageListResult();
}

final class PackageListPage extends PackageListResult {
  PackageListPage({
    required Iterable<PackageInfo> packages,
    this.continuation,
    this.isFallback = false,
  }) : packages = List.unmodifiable(packages);

  final List<PackageInfo> packages;
  final Uri? continuation;
  final bool isFallback;
}

final class PackageListFailure extends PackageListResult {
  const PackageListFailure(this.message);

  final String message;
}
