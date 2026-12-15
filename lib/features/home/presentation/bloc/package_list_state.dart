part of 'package_list_bloc.dart';

final class PackageListState {
  const PackageListState._({
    this.query = '',
    this.category,
    this.packages = const [],
    this.continuation,
    this.isLoading = false,
    this.isFallback = false,
    this.error,
  });

  final String query;
  final PackageCategory? category;
  final List<PackageInfo> packages;
  final Uri? continuation;
  final bool isLoading;
  final bool isFallback;
  final String? error;

  bool get hasMore => continuation != null;
}
