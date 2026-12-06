part of 'home_bloc.dart';

sealed class HomeEvent {
  const HomeEvent();
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeQueryChanged extends HomeEvent {
  const HomeQueryChanged(this.query);
  final String query;
}

final class HomeNextPageRequested extends HomeEvent {
  const HomeNextPageRequested();
}

final class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}

final class _HomeQuerySettled extends HomeEvent {
  const _HomeQuerySettled(this.generation);
  final int generation;
}
