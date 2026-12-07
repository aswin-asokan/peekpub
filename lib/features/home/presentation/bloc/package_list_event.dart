part of 'package_list_bloc.dart';

sealed class PackageListEvent {
  const PackageListEvent();
}

final class PackageListStarted extends PackageListEvent {
  const PackageListStarted();
}

final class PackageQueryChanged extends PackageListEvent {
  const PackageQueryChanged(this.query);
  final String query;
}

final class PackageListNextPageRequested extends PackageListEvent {
  const PackageListNextPageRequested();
}

final class PackageListRefreshRequested extends PackageListEvent {
  const PackageListRefreshRequested() : _completion = null;
  PackageListRefreshRequested._(this._completion);

  final Completer<void>? _completion;
}

final class _PackageQuerySettled extends PackageListEvent {
  const _PackageQuerySettled(this.generation);
  final int generation;
}

final class PackageCategoryChanged extends PackageListEvent {
  const PackageCategoryChanged(this.category);
  final PackageCategory category;
}
