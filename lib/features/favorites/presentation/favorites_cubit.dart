import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

typedef FavoritesState = ({
  List<Favorite>? packages,
  bool loadFailed,
  bool checking,
  bool notificationsEnabled,
});

final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this.database, this._checker, this._logger)
    : super((
        packages: null,
        loadFailed: false,
        checking: false,
        notificationsEnabled: false,
      ));

  final FavoritesDatabase database;
  final FavoriteUpdateChecker _checker;
  final AppLogger _logger;
  int _loadGeneration = 0;
  Future<FavoriteCheckOutcome>? _currentCheck;

  @override
  Future<void> close() async {
    await super.close();
    await _currentCheck;
  }

  Future<void> reload() async {
    final generation = ++_loadGeneration;
    try {
      final packages = await database.loadFavorites();
      final enabled = await database.notificationsEnabled();
      if (isClosed || generation != _loadGeneration) return;
      if (state.packages == null) {
        _logger.record(LogEvent.favoritesLoad, LogOutcome.succeeded);
      }
      _emit(packages: packages, enabled: enabled, loadFailed: false);
    } catch (_) {
      if (isClosed || generation != _loadGeneration) return;
      _logger.record(
        LogEvent.favoritesLoad,
        LogOutcome.failed,
        failure: LogFailure.storage,
      );
      _emit(loadFailed: true);
    }
  }

  Future<bool> add(
    String name,
    String version, {
    StableReleaseSnapshot? stableRelease,
  }) => _change(
    LogEvent.favoriteSave,
    () => database.addFavorite(
      SavedPackage(
        name: name,
        version: version,
        savedAt: DateTime.now().toUtc(),
      ),
      stableRelease: stableRelease,
    ),
  );

  Future<bool> remove(int id) =>
      _change(LogEvent.favoriteRemove, () => database.removeFavorite(id));

  Future<bool> markUpdated(Favorite favorite) => _change(
    LogEvent.favoriteMarkUpdated,
    () => database.markFavoriteUpdated(favorite),
  );

  Future<bool> setNotificationsEnabled(bool enabled) async {
    final saved = await _change(
      LogEvent.favoriteNotifications,
      () => database.setNotificationsEnabled(enabled),
    );
    if (saved && enabled && !isClosed) unawaited(check());
    return saved;
  }

  Future<FavoriteCheckOutcome> check({bool force = false}) async {
    if (isClosed || state.checking) return FavoriteCheckOutcome.busy;
    _emit(checking: true);
    final result = await (_currentCheck = _checker.check(force: force));
    _currentCheck = null;
    if (!isClosed) {
      await reload();
      if (!isClosed) _emit(checking: false);
    }
    return result;
  }

  Future<bool> _change(LogEvent event, Future<void> Function() change) async {
    try {
      await change();
      _logger.record(event, LogOutcome.succeeded);
      await reload();
      return true;
    } catch (_) {
      _logger.record(event, LogOutcome.failed, failure: LogFailure.storage);
      return false;
    }
  }

  void _emit({
    List<Favorite>? packages,
    bool? loadFailed,
    bool? checking,
    bool? enabled,
  }) => emit((
    packages: packages ?? state.packages,
    loadFailed: loadFailed ?? state.loadFailed,
    checking: checking ?? state.checking,
    notificationsEnabled: enabled ?? state.notificationsEnabled,
  ));
}
