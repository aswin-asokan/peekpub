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
  Timer? _debounce;
  String _input = '';
  int _generation = 0;

  Future<void> _onEvent(HomeEvent event, Emitter<HomeState> emit) async {
    if (isClosed) return;

    switch (event) {
      case HomeStarted() || HomeRefreshRequested():
        return _restart(emit);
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
    // Invalidate the current request as soon as the input changes.
    final generation = ++_generation;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!isClosed) add(_HomeQuerySettled(generation));
    });
  }

  Future<void> _restart(Emitter<HomeState> emit) {
    _debounce?.cancel();
    _debounce = null;
    _generation++;
    return _load(HomeState._(query: _input), emit);
  }

  Future<void> _load(HomeState page, Emitter<HomeState> emit) async {
    final generation = _generation;
    emit(
      HomeState._(
        query: page.query,
        packages: page.packages,
        nextPage: page.nextPage,
        hasMore: page.hasMore,
        isLoading: true,
      ),
    );

    final result = await _repository.fetchPackages(
      searchQuery: page.query,
      page: page.nextPage,
    );
    if (isClosed || emit.isDone || generation != _generation) return;

    switch (result) {
      case PackageListPage(:final packages, :final hasMore):
        emit(
          HomeState._(
            query: page.query,
            packages: List.unmodifiable([...page.packages, ...packages]),
            nextPage: page.nextPage + 1,
            hasMore: hasMore,
          ),
        );
      case PackageListFailure(:final message):
        emit(
          HomeState._(
            query: page.query,
            packages: page.packages,
            nextPage: page.nextPage,
            hasMore: false,
            error: message,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
