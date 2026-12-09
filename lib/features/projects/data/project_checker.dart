import 'package:drift/drift.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

class ProjectChecker {
  ProjectChecker(this._database, this._read, this._logger, {this.sendSummary});

  final FavoritesDatabase _database;
  final Future<PackageReleaseMetadata> Function(String) _read;
  final AppLogger _logger;
  final Future<bool> Function(int)? sendSummary;

  Future<bool> checkWithinClaim(
    int claim, {
    required DateTime deadline,
    bool force = false,
  }) async {
    final table = _database.projectPackages;
    final now = DateTime.now().toUtc();
    final due =
        await (_database.select(table)
              ..orderBy([
                (row) => OrderingTerm.asc(row.nextCheckAt),
                (row) => OrderingTerm.asc(row.id),
              ])
              ..where(
                (row) => force
                    ? const Constant(true)
                    : row.nextCheckAt.isNull() |
                          row.nextCheckAt.isSmallerOrEqualValue(now),
              ))
            .get();
    if (due.isNotEmpty) {
      _logger.record(LogEvent.projectCheck, LogOutcome.started);
    }
    var partial = false;
    for (var offset = 0; offset < due.length; offset += 3) {
      if (!DateTime.now().isBefore(deadline)) {
        partial = true;
        break;
      }
      final throttle = await _database.throttledUntil();
      if (throttle != null && throttle.isAfter(DateTime.now())) {
        partial = true;
        break;
      }
      final results = await Future.wait(
        due
            .skip(offset)
            .take(3)
            .map((entry) async => (entry, await _read(entry.name))),
      );
      for (final (entry, result) in results) {
        final release = result.release;
        final retry =
            release.status == PackageReleaseStatus.retry ||
            release.status == PackageReleaseStatus.malformed;
        final found = release.status == PackageReleaseStatus.found;
        partial |= !found;
        final checkedAt = DateTime.now().toUtc();
        final later = checkedAt.add(Duration(minutes: retry ? 15 : 24 * 60));
        final retryAt = release.retryAt;
        if (retryAt != null && retryAt.isAfter(DateTime.now())) {
          final current = await _database.throttledUntil();
          if (current == null || retryAt.isAfter(current)) {
            await _database.deferRequestsUntil(retryAt, claim);
          }
        }
        final pending =
            entry.pending ||
            (entry.checked &&
                found &&
                ((release.version != null &&
                        (entry.latest == null ||
                            isNewerPubVersion(
                              release.version,
                              entry.latest!,
                            ))) ||
                    (entry.discontinued == false &&
                        result.discontinued == true)));
        final preserve = !found;
        await (_database.update(table)..where(
              (row) => row.id.equals(entry.id) & existsQuery(_active(claim)),
            ))
            .write(
              ProjectPackagesCompanion(
                checked: Value(entry.checked || found),
                latest: preserve
                    ? const Value.absent()
                    : Value(release.version),
                discontinued: result.discontinued == null
                    ? const Value.absent()
                    : Value(result.discontinued),
                publishedAt: preserve
                    ? const Value.absent()
                    : Value(result.publishedAt),
                pending: Value(pending),
                unavailable: Value(!found),
                lastCheckedAt: found ? Value(checkedAt) : const Value.absent(),
                nextCheckAt: Value(
                  retryAt != null && retryAt.isAfter(later) ? retryAt : later,
                ),
              ),
            );
      }
    }
    if (due.isNotEmpty) {
      _logger.record(
        LogEvent.projectCheck,
        partial ? LogOutcome.failed : LogOutcome.succeeded,
        failure: partial ? LogFailure.unavailable : null,
      );
    }
    final send = sendSummary;
    if (send == null) return !partial;
    try {
      await _database.transaction(() async {
        final settings = await _active(claim).getSingleOrNull();
        if (settings?.projectNotificationsEnabled != true) return;
        final pending = await (_database.select(
          table,
        )..where((row) => row.pending.equals(true))).get();
        if (pending.isEmpty) return;
        if (await send(pending.length)) {
          await (_database.update(table)
                ..where((row) => row.id.isIn(pending.map((entry) => entry.id))))
              .write(const ProjectPackagesCompanion(pending: Value(false)));
          _logger.record(LogEvent.projectNotifications, LogOutcome.succeeded);
        }
      });
    } catch (_) {
      _logger.record(
        LogEvent.projectNotifications,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
    }
    return !partial;
  }

  SimpleSelectStatement<$UpdateSettingsTable, UpdateSettingsData> _active(
    int claim,
  ) =>
      _database.select(_database.updateSettings)
        ..where((row) => row.id.equals(1) & row.leaseUntil.equals(claim));
}
