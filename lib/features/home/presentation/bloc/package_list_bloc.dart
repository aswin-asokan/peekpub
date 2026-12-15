import 'dart:async';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';

part 'package_list_event.dart';
part 'package_list_state.dart';

class PackageListBloc extends Bloc<PackageListEvent, PackageListState> {
  PackageListBloc.browse(PackageRepository repository)
    : this._(repository, PackageCategory.latest);

  PackageListBloc.search(PackageRepository repository)
    : this._(repository, null);

  PackageListBloc._(this._repository, PackageCategory? category)
    : super(PackageListState._(category: category)) {
    on<PackageListEvent>(_onEvent);
  }

  final PackageRepository _repository;
  final _loadedContinuations = <Uri>{};
  Timer? _debounce;
  PackageRequestCancellation? _pending;
  bool _refreshing = false;
  int _generation = 0;

  Future<void> refresh() {
    if (isClosed) return Future.value();
    final completion = Completer<void>();
    add(PackageListRefreshRequested._(completion));
    return completion.future;
  }

  Future<void> _onEvent(
    PackageListEvent event,
    Emitter<PackageListState> emit,
  ) async {
    if (isClosed) return;

    switch (event) {
      case PackageListStarted():
        if (state.category != null) return _restart(state, emit);
      case PackageListRefreshRequested(:final _completion):
        try {
          if (_debounce == null &&
              !_refreshing &&
              (state.category != null || state.query.characters.length >= 2)) {
            final request = _restart(state, emit, refreshMetadata: true);
            await Future.any([request, _pending!.whenCancelled]);
          }
        } finally {
          _completion?.complete();
        }
      case PackageCategoryChanged(:final category):
        if (state.category != null && category != state.category) {
          return _restart(PackageListState._(category: category), emit);
        }
      case PackageQueryChanged(:final query):
        if (state.category == null) _scheduleSearch(query.trim(), emit);
      case _PackageQuerySettled(:final generation):
        if (generation == _generation) return _restart(state, emit);
      case PackageListNextPageRequested():
        if (!state.isLoading && state.hasMore) {
          return _load(state, emit);
        }
    }
  }

  void _scheduleSearch(String query, Emitter<PackageListState> emit) {
    if (query == state.query) return;
    _resetRequest();
    final canSearch = query.characters.length >= 2;
    emit(PackageListState._(query: query, isLoading: canSearch));
    if (!canSearch) return;

    final generation = _generation;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!isClosed) add(_PackageQuerySettled(generation));
    });
  }

  Future<void> _restart(
    PackageListState page,
    Emitter<PackageListState> emit, {
    bool refreshMetadata = false,
  }) {
    _resetRequest();
    _refreshing = refreshMetadata;
    return _load(
      PackageListState._(query: page.query, category: page.category),
      emit,
      refreshMetadata: refreshMetadata,
    );
  }

  void _resetRequest() {
    _debounce?.cancel();
    _debounce = null;
    _pending?.cancel();
    _pending = null;
    _generation++;
    _loadedContinuations.clear();
    _refreshing = false;
  }

  Future<void> _load(
    PackageListState page,
    Emitter<PackageListState> emit, {
    bool refreshMetadata = false,
  }) async {
    final generation = _generation;
    final cancellation = _pending = PackageRequestCancellation();
    emit(
      PackageListState._(
        query: page.query,
        category: page.category,
        packages: page.packages,
        continuation: page.continuation,
        isLoading: true,
      ),
    );

    final result = await _repository.fetchPackages(
      searchQuery: page.query,
      category: page.category,
      continuation: page.continuation,
      cancellation: cancellation,
      refreshMetadata: refreshMetadata,
    );
    if (isClosed || emit.isDone || generation != _generation) return;
    _pending = null;
    _refreshing = false;

    switch (result) {
      case PackageListPage(
        :final packages,
        :final continuation,
        :final isFallback,
      ):
        final previous = page.continuation;
        if (previous != null) _loadedContinuations.add(previous);
        final names = page.packages.map((package) => package.name).toSet();
        emit(
          PackageListState._(
            query: page.query,
            category: page.category,
            isFallback: isFallback,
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
          PackageListState._(
            query: page.query,
            category: page.category,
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
