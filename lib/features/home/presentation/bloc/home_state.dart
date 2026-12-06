part of 'home_bloc.dart';

final class HomeState {
  const HomeState._({
    this.query = '',
    this.packages = const [],
    this.nextPage = 1,
    this.hasMore = true,
    this.isLoading = false,
    this.error,
  });

  final String query;
  final List<PackageInfo> packages;
  final int nextPage;
  final bool hasMore;
  final bool isLoading;
  final String? error;
}
