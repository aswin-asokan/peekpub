import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_store_native.dart'
    if (dart.library.js_interop) 'package:trelza_peekpub/core/logging/log_store_web.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/projects/data/project_checker.dart';
import 'package:trelza_peekpub/features/settings/data/shared_preferences_locale_repository.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';
import 'package:workmanager/workmanager.dart';

const _taskId = 'com.trelza.peekpub.favorite-updates';

Future<bool> scheduleFavoriteBackgroundChecks(AppLogger logger) async {
  if (!supportsFavoriteNotifications) return false;
  try {
    final workmanager = Workmanager();
    await workmanager.initialize(favoriteUpdateDispatcher);
    await workmanager.registerPeriodicTask(
      _taskId,
      _taskId,
      frequency: const Duration(days: 1),
      initialDelay: const Duration(days: 1),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
    logger.record(LogEvent.favoriteSchedule, LogOutcome.succeeded);
    return true;
  } catch (_) {
    logger.record(
      LogEvent.favoriteSchedule,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    return false;
  }
}

@pragma('vm:entry-point')
void favoriteUpdateDispatcher() {
  Workmanager().executeTask((task, _) async {
    if (task != _taskId) return true;
    final database = FavoritesDatabase.open();
    final client = http.Client();
    final logger = AppLogger(createLogStore());
    final notifications = FavoriteNotifications();
    try {
      final pubDev = PubDevService(client, logger: logger);
      Future<bool> summary(int count, {bool projects = false}) async {
        final preferences = await SharedPreferences.getInstance();
        final language = SharedPreferencesLocaleRepository(preferences).read();
        return notifications.showSummary(
          lookupAppLocalizations(Locale(language.code)),
          count,
          projects: projects,
        );
      }

      final projects = ProjectChecker(
        database,
        pubDev.fetchReleaseMetadata,
        logger,
        sendSummary: (count) => summary(count, projects: true),
      );
      final checker = FavoriteUpdateChecker(
        database: database,
        readRelease: pubDev.fetchReleaseMetadata,
        sendSummary: summary,
        checkProjects: projects.checkWithinClaim,
        logger: logger,
      );
      final result = await checker.check(background: true);
      return result != FavoriteCheckOutcome.failed;
    } finally {
      client.close();
      await database.close();
      await logger.flush();
    }
  });
}
