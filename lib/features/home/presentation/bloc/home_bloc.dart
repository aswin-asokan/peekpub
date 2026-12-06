import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(const HomeState._()) {
    on<HomeEvent>(_onEvent);
  }

  final PackageRepository _repository;
  final _loadedContinuations = <Uri>{};
  Timer? _debounce;
  PackageRequestCancellation? _pending;
  String _input = '';
  bool _refreshing = false;
  int _generation = 0;

  Future<void> _onEvent(HomeEvent event, Emitter<HomeState> emit) async {
    if (isClosed) return;

    switch (event) {
      case HomeStarted():
        return _restart(emit);
      case HomeRefreshRequested():
        if (_debounce != null || !_refreshing) {
          return _restart(emit, refreshMetadata: true);
        }
      case HomeQueryChanged(:final query):
        _scheduleSearch(query.trim());
      case _HomeQuerySettled(:final generation):
        if (generation == _generation) return _restart(emit);
      case HomeNextPageRequested():
        if (_debounce == null && !state.isLoading && state.hasMore) {
          return _load(state, emit);
        }
    }
  }

  void _scheduleSearch(String query) {
    if (query == _input) return;
    _input = query;
    _pending?.cancel();
    final generation = ++_generation;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!isClosed) add(_HomeQuerySettled(generation));
    });
  }

  Future<void> _restart(
    Emitter<HomeState> emit, {
    bool refreshMetadata = false,
  }) {
    _debounce?.cancel();
    _debounce = null;
    _pending?.cancel();
    _generation++;
    _loadedContinuations.clear();
    _refreshing = refreshMetadata;
    return _load(
      HomeState._(query: _input),
      emit,
      refreshMetadata: refreshMetadata,
    );
  }

  Future<void> _load(
    HomeState page,
    Emitter<HomeState> emit, {
    bool refreshMetadata = false,
  }) async {
    final generation = _generation;
    final cancellation = _pending = PackageRequestCancellation();
    emit(
      HomeState._(
        query: page.query,
        packages: page.packages,
        continuation: page.continuation,
        isLoading: true,
      ),
    );

    final result = await _repository.fetchPackages(
      searchQuery: page.query,
      continuation: page.continuation,
      cancellation: cancellation,
      refreshMetadata: refreshMetadata,
    );
    if (isClosed || emit.isDone || generation != _generation) return;
    _pending = null;
    _refreshing = false;

    switch (result) {
      case PackageListPage(:final packages, :final continuation):
        final previous = page.continuation;
        if (previous != null) _loadedContinuations.add(previous);
        final names = page.packages.map((package) => package.name).toSet();
        emit(
          HomeState._(
            query: page.query,
            packages: List.unmodifiable([
              ...page.packages,
              ...packages.where((package) => names.add(package.name)),
            ]),
            continuation: _loadedContinuations.contains(continuation)
                ? null
                : continuation,
          ),
        );
      case PackageListFailure(:final message):
        emit(
          HomeState._(
            query: page.query,
            packages: page.packages,
            continuation: page.continuation,
            error: message,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _pending?.cancel();
    return super.close();
  }
}
