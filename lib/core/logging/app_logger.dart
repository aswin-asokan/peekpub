import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart' as logging;
import 'package:trelza_peekpub/core/logging/log_store.dart';

enum LogEvent {
  startup('Startup'),
  appResumed('App resumed'),
  appHidden('App hidden'),
  appDetached('App detached'),
  frameworkError('Flutter framework error'),
  uncaughtError('Unhandled platform error'),
  browse('Browse'),
  search('Search'),
  browseNextPage('Browse next page'),
  searchNextPage('Search next page'),
  searchFallback('Local package search'),
  packageDetails('Package details'),
  themeSave('Save theme'),
  externalLink('Open external link'),
  share('Share'),
  export('Export logs'),
  favoritesLoad('Load favorites'),
  favoriteSave('Save favorite'),
  favoriteMarkUpdated('Mark favorite updated'),
  favoriteRemove('Remove favorite'),
  favoriteCheck('Check favorite releases'),
  favoriteNotifications('Favorite notifications'),
  notificationOpen('Open notification'),
  favoriteSchedule('Schedule favorite checks'),
  dataImport('Import app data'),
  dataExport('Export app data'),
  projectImport('Read project manifests'),
  projectIcon('Choose project icon'),
  projectSave('Save projects'),
  projectMarkUpdated('Mark project package updated'),
  projectRemove('Remove project'),
  projectCheck('Check project releases'),
  projectSdkCheck('Check SDK releases'),
  projectNotifications('Project notifications');

  const LogEvent(this.label);
  final String label;
}

enum LogRoute {
  home,
  search,
  package,
  favorites,
  projects,
  project,
  projectEditor,
  projectDependencySearch,
  settings,
  appearance,
  settingsNotifications,
  settingsData,
  settingsHelp,
  unknown,
}

enum PubDevEndpoint {
  packages('/api/packages'),
  search('/api/search'),
  packageNames('/api/package-name-completion-data'),
  score('/api/packages/{package}/score'),
  package('/api/packages/{package}');

  const PubDevEndpoint(this.path);
  final String path;
}

enum LogOutcome { started, succeeded, failed, cancelled, unknown }

enum LogFailure {
  invalidInput,
  http,
  network,
  response,
  unavailable,
  storage,
  unexpected,
}

class AppLogger {
  AppLogger(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _retainedDays = 5;
  static const _recentLimit = 1000;

  final LogStore _store;
  final DateTime Function() _now;
  final _recent = Queue<({String day, String line})>();
  late final _logger = logging.Logger(
    level: logging.Level.info,
    filter: logging.ProductionFilter(),
    printer: _AppLogPrinter(),
    output: _StorageOutput(_append),
  );
  Future<void> _pending = Future.value();
  String? _activeDay;
  int _requestId = 0;

  Future<void> flush() => _pending;

  void record(
    LogEvent event,
    LogOutcome outcome, {
    LogFailure? failure,
    int? httpStatus,
  }) {
    final severity = switch ((event, outcome)) {
      (
        LogEvent.frameworkError || LogEvent.uncaughtError || LogEvent.startup,
        LogOutcome.failed,
      ) =>
        logging.Level.error,
      (_, LogOutcome.failed) => logging.Level.warning,
      _ => logging.Level.info,
    };
    final status = _validStatus(httpStatus) ? ' ($httpStatus)' : '';
    final category = failure == null ? '' : ' [${failure.name}]';
    _write(severity, '${event.label}: ${outcome.name}$status$category');
  }

  void navigation(LogRoute? from, LogRoute to) {
    _write(
      logging.Level.info,
      'Navigation: ${from?.name ?? 'launch'} -> ${to.name}',
    );
  }

  Future<http.Response> trackGet(
    PubDevEndpoint endpoint,
    Future<http.Response> Function() request,
  ) async {
    final id = ++_requestId;
    final stopwatch = Stopwatch()..start();
    final target = 'GET ${endpoint.path}';
    try {
      final response = await request();
      final status = response.statusCode;
      final success = status >= 200 && status < 300;
      final level = switch (status) {
        >= 500 => logging.Level.error,
        >= 200 && < 300 => logging.Level.info,
        _ => logging.Level.warning,
      };
      final outcome = success ? 'success' : 'failure';
      final code = _validStatus(status) ? ' ($status)' : '';
      _write(
        level,
        'Network $outcome [$id]: $target$code ${stopwatch.elapsedMilliseconds}ms',
      );
      return response;
    } on http.RequestAbortedException {
      _write(
        logging.Level.info,
        'Network cancelled [$id]: $target ${stopwatch.elapsedMilliseconds}ms',
      );
      rethrow;
    } catch (_) {
      _write(
        logging.Level.error,
        'Network failure [$id]: $target ${stopwatch.elapsedMilliseconds}ms [network]',
      );
      rethrow;
    }
  }

  bool _validStatus(int? status) =>
      status != null && status >= 100 && status <= 599;

  void _write(logging.Level severity, String message) {
    _logger.log(severity, message, time: _now().toUtc());
  }

  void _append(String day, String line) {
    if (kDebugMode) debugPrint(line);
    _schedule(() async {
      if (_recent.length == _recentLimit) _recent.removeFirst();
      _recent.addLast((day: day, line: line));
      await _store.append(day, '$line\n');
      if (_activeDay != day) {
        final days = await _store.days();
        final keep = _daysToKeep(days, activeDay: day);
        for (final expired in days.where((date) => !keep.contains(date))) {
          await _store.delete(expired);
        }
        _activeDay = day;
      }
    });
  }

  Future<String> snapshot() => _schedule(() async {
    final recentByDay = <String, StringBuffer>{};
    for (final entry in _recent) {
      recentByDay.putIfAbsent(entry.day, StringBuffer.new).writeln(entry.line);
    }
    final activeDay = _recent.lastOrNull?.day;
    List<String> storedDays;
    try {
      storedDays = await _store.days();
    } catch (_) {
      if (recentByDay.isEmpty) rethrow;
      storedDays = const [];
    }
    final days = _daysToKeep([
      ...storedDays,
      ...recentByDay.keys,
    ], activeDay: activeDay).toList()..sort();
    final contents = StringBuffer();
    for (final day in days) {
      if (storedDays.contains(day)) {
        try {
          final saved = await _store.read(day);
          if (saved.isNotEmpty) {
            contents.write(saved);
            continue;
          }
        } catch (_) {
          if (!recentByDay.containsKey(day)) rethrow;
        }
      }
      contents.write(recentByDay[day]?.toString() ?? '');
    }
    return contents.toString();
  });

  Set<String> _daysToKeep(Iterable<String> days, {required String? activeDay}) {
    final newest = days.toSet().toList()..sort((a, b) => b.compareTo(a));
    // Include the active day even after a clock change.
    return {
      ?activeDay,
      ...newest
          .where((day) => day != activeDay)
          .take(activeDay == null ? _retainedDays : _retainedDays - 1),
    };
  }

  Future<T> _schedule<T>(Future<T> Function() operation) {
    final result = _pending.then((_) => operation());
    // Logging should never interrupt the app, including after a disk failure.
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}

class _StorageOutput extends logging.LogOutput {
  _StorageOutput(this._append);

  final void Function(String day, String line) _append;

  @override
  void output(logging.OutputEvent event) {
    final day = event.origin.time.toIso8601String().substring(0, 10);
    _append(day, event.lines.single);
  }
}

class _AppLogPrinter extends logging.LogPrinter {
  @override
  List<String> log(logging.LogEvent event) {
    final time = event.time
        .toIso8601String()
        .substring(0, 23)
        .replaceFirst('T', ' ');
    final level = switch (event.level) {
      logging.Level.warning => 'WARN',
      _ => event.level.name.toUpperCase(),
    };
    return ['${time}Z ${level.padRight(5)} ${event.message}'];
  }
}
