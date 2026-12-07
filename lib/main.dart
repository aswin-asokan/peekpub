import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/app/app.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_store_native.dart'
    if (dart.library.js_interop) 'package:trelza_peekpub/core/logging/log_store_web.dart';
import 'package:trelza_peekpub/features/settings/data/shared_preferences_locale_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final logger = AppLogger(createLogStore());
  FlutterError.onError = (_) => logger.record(
    LogEvent.frameworkError,
    LogOutcome.failed,
    failure: LogFailure.unexpected,
  );
  PlatformDispatcher.instance.onError = (_, _) {
    logger.record(
      LogEvent.uncaughtError,
      LogOutcome.failed,
      failure: LogFailure.unexpected,
    );
    return true;
  };

  logger.record(LogEvent.startup, LogOutcome.started);
  try {
    final preferences = await SharedPreferences.getInstance();
    runApp(
      PeekPubApp(
        locales: SharedPreferencesLocaleRepository(preferences),
        preferences: preferences,
        logger: logger,
      ),
    );
    logger.record(LogEvent.startup, LogOutcome.succeeded);
  } catch (_) {
    logger.record(
      LogEvent.startup,
      LogOutcome.failed,
      failure: LogFailure.storage,
    );
    rethrow;
  }
}
