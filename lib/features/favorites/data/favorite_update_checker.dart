import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

enum FavoriteCheckOutcome { complete, partial, busy, failed }

typedef ReadStableRelease = Future<PackageReleaseMetadata> Function(
  String package,
);
typedef SendFavoriteSummary = Future<bool> Function(int count);

final class FavoriteUpdateChecker {
  FavoriteUpdateChecker({
    required this._database,
    required this._readRelease,
    this._sendSummary,
    this.checkProjects,
    required this._logger,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const _claimDuration = Duration(minutes: 2);
  static const _requestConcurrency = 3;

  final FavoritesDatabase _database;
  final ReadStableRelease _readRelease;
  final SendFavoriteSummary? _sendSummary;
  final Future<bool> Function(
    int claim, {
    required DateTime deadline,
    bool force,
  })?
  checkProjects;
  final AppLogger _logger;
  final DateTime Function() _now;

  Future<FavoriteCheckOutcome> check({
    bool force = false,
    bool background = false,
    bool projectsOnly = false,
  }) async {
    try {
      final started = _now().toUtc();
      // Stay within iOS's short app-refresh window. Unchecked rows remain due.
      final budget = Duration(seconds: background ? 20 : 55);
      final latestStart = started.add(budget);
      final claim = await _database.claimCheck(started, _claimDuration);
      if (claim == null) return FavoriteCheckOutcome.busy;
      try {
        final throttle = await _database.throttledUntil();
        if (throttle != null && throttle.isAfter(started)) {
          return FavoriteCheckOutcome.partial;
        }
        if (projectsOnly || !force) {
          try {
            final complete = await checkProjects?.call(
              claim,
              deadline: projectsOnly
                  ? latestStart
                  : started.add(Duration(seconds: background ? 7 : 12)),
              force: projectsOnly && force,
            );
            if (projectsOnly) {
              return complete == true
                  ? FavoriteCheckOutcome.complete
                  : FavoriteCheckOutcome.partial;
            }
          } catch (_) {
            _logger.record(
              LogEvent.projectCheck,
              LogOutcome.failed,
              failure: LogFailure.unexpected,
            );
            if (projectsOnly) return FavoriteCheckOutcome.failed;
          }
        }
        final afterProjects = await _database.throttledUntil();
        if (afterProjects != null && afterProjects.isAfter(_now())) {
          return FavoriteCheckOutcome.partial;
        }
        final due = await _database.dueFavorites(started, force: force);
        if (due.isNotEmpty) {
          _logger.record(LogEvent.favoriteCheck, LogOutcome.started);
        }
        var partial = false;
        for (var i = 0; i < due.length; i += _requestConcurrency) {
          if (!_now().isBefore(latestStart)) {
            partial = true;
            break;
          }
          final batch = due.skip(i).take(_requestConcurrency);
          final results = await Future.wait(
            batch.map(
              (favorite) async => (favorite, await _readRelease(favorite.name)),
            ),
          );
          DateTime? deferUntil;
          for (final (favorite, metadata) in results) {
            final result = metadata.release;
            await _saveResult(favorite, metadata, claim);
            if (result.status != PackageReleaseStatus.found) partial = true;
            final retryAt = result.retryAt;
            if (retryAt != null &&
                (deferUntil == null || retryAt.isAfter(deferUntil))) {
              deferUntil = retryAt;
            }
          }
          if (deferUntil != null && deferUntil.isAfter(_now())) {
            await _database.deferRequestsUntil(deferUntil, claim);
            break;
          }
        }
        await _notify(claim);
        if (due.isNotEmpty) {
          _logger.record(
            LogEvent.favoriteCheck,
            partial ? LogOutcome.failed : LogOutcome.succeeded,
            failure: partial ? LogFailure.unavailable : null,
          );
        }
        return partial
            ? FavoriteCheckOutcome.partial
            : FavoriteCheckOutcome.complete;
      } finally {
        await _database.releaseCheck(claim);
      }
    } catch (_) {
      _logger.record(
        LogEvent.favoriteCheck,
        LogOutcome.failed,
        failure: LogFailure.unexpected,
      );
      return FavoriteCheckOutcome.failed;
    }
  }

  Future<void> _saveResult(
    Favorite favorite,
    PackageReleaseMetadata metadata,
    int claim,
  ) {
    final result = metadata.release;
    final now = _now().toUtc();
    final failed = switch (result.status) {
      PackageReleaseStatus.retry || PackageReleaseStatus.malformed => true,
      PackageReleaseStatus.found || PackageReleaseStatus.missing => false,
    };
    final failures = failed ? math.min(favorite.failures + 1, 8) : 0;
    final next = now.add(
      failed
          ? Duration(minutes: 5 * (1 << (failures - 1)))
          : favoriteReleaseCheckInterval,
    );
    final requested = result.retryAt;
    return _database.updateCheckResult(
      favorite.id,
      FavoritesCompanion(
        latestVersion: failed ? const Value.absent() : Value(result.version),
        publishedAt: failed
            ? const Value.absent()
            : Value(metadata.publishedAt),
        discontinued: switch (result.status) {
          PackageReleaseStatus.missing => const Value(null),
          PackageReleaseStatus.found when metadata.discontinued != null =>
            Value(metadata.discontinued),
          _ => const Value.absent(),
        },
        lastCheckedAt: Value(now),
        nextCheckAt: Value(
          requested != null && requested.isAfter(next) ? requested : next,
        ),
        failures: Value(failures),
      ),
      claim,
    );
  }

  Future<void> _notify(int claim) async {
    final send = _sendSummary;
    if (send == null || !await _database.canSendNotifications(claim)) return;
    final pending = (await _database.loadFavorites()).where((favorite) {
      return isNewerPubVersion(favorite.latestVersion, favorite.savedVersion) &&
          isNewerPubVersion(
            favorite.latestVersion,
            favorite.notifiedVersion ?? favorite.savedVersion,
          );
    }).toList();
    if (pending.isEmpty) return;

    try {
      if (await send(pending.length)) {
        await _database.recordNotifications(pending, claim);
        _logger.record(LogEvent.favoriteNotifications, LogOutcome.succeeded);
      }
    } catch (_) {
      _logger.record(
        LogEvent.favoriteNotifications,
        LogOutcome.failed,
        failure: LogFailure.unexpected,
      );
    }
  }
}
