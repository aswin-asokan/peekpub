part of 'home_bloc.dart';

final class HomeState {
  const HomeState._({
    this.query = '',
    this.packages = const [],
    this.continuation,
    this.isLoading = false,
    this.error,
  });

  final String query;
  final List<PackageInfo> packages;
  final Uri? continuation;
  final bool isLoading;
  final String? error;

  bool get hasMore => continuation != null;
}
