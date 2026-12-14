import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/app/update_check_timer.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'desktop checks survive minimize, stop on quit and catch up once',
    (tester) async {
      var checks = 0;
      var refreshes = 0;
      final timer = UpdateCheckTimer(
        desktop: true,
        refresh: () => refreshes++,
        check: () => checks++,
      );
      timer.update(AppLifecycleState.resumed);
      timer.update(AppLifecycleState.inactive);
      timer.update(AppLifecycleState.hidden);
      await tester.pump(const Duration(minutes: 5));
      expect((checks, refreshes), (1, 1));
      timer.update(AppLifecycleState.resumed);
      await tester.pump(const Duration(minutes: 5));
      expect((checks, refreshes), (2, 2));
      timer.update(AppLifecycleState.detached);
      await tester.pump(const Duration(days: 1));
      expect(checks, 2);
      timer.update(AppLifecycleState.resumed);
      expect(refreshes, 3);
      timer.stop();
    },
  );

  testWidgets('mobile leaves background work to the OS', (tester) async {
    final timer = UpdateCheckTimer(
      desktop: false,
      refresh: () {},
      check: () => fail('background tick'),
    );
    timer.update(AppLifecycleState.resumed);
    timer.update(AppLifecycleState.inactive);
    await tester.pump(const Duration(minutes: 5));
    expect(timer.active, isFalse);
  });

  testWidgets(
    'Apple initialization defers permission until the user enables alerts',
    (tester) async {
      const channel = MethodChannel(
        'dexterous.com/flutter/local_notifications',
      );
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.method);
        if (call.method == 'initialize') {
          expect(call.arguments['requestAlertPermission'], isFalse);
          return false;
        }
        return true;
      });
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        IOSFlutterLocalNotificationsPlugin.registerWith();
      } else {
        MacOSFlutterLocalNotificationsPlugin.registerWith();
      }
      final alerts = FavoriteNotifications();
      await alerts.initialize();
      expect(calls, ['initialize']);
      expect(await alerts.requestPermission(), isTrue);
      expect(calls, ['initialize', 'requestPermissions']);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }),
  );

  for (final platform in [
    TargetPlatform.macOS,
    TargetPlatform.linux,
    TargetPlatform.windows,
  ]) {
    test(
      '$platform posts distinct summaries and routes only known clicks',
      () async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        expect(supportsFavoriteNotifications, isTrue);
        expect(supportsBackgroundChecks, isFalse);
        final plugin = switch (platform) {
          TargetPlatform.macOS => _Mac(),
          TargetPlatform.linux => _Linux(),
          _ => _Windows(),
        };
        FlutterLocalNotificationsPlatform.instance = plugin;
        final alerts = FavoriteNotifications();
        final opened = <String>[];
        await alerts.initialize(
          onOpen: () => opened.add('favorites'),
          onOpenProjects: () => opened.add('projects'),
        );
        final loc = lookupAppLocalizations(const Locale('en'));
        expect(await alerts.requestPermission(), isTrue);
        expect(await alerts.showSummary(loc, 1), isTrue);
        expect(await alerts.showSummary(loc, 2, projects: true), isTrue);
        expect(plugin.shown, {401: 'favorites', 402: 'projects'});
        for (final value in [...plugin.shown.values, 'ignored']) {
          plugin.callback!(
            NotificationResponse(
              notificationResponseType:
                  NotificationResponseType.selectedNotification,
              payload: value,
            ),
          );
        }
        expect(opened, ['favorites', 'projects']);
        if (plugin is _Mac) {
          plugin.allowed = false;
          expect(await alerts.requestPermission(), isFalse);
          expect(await alerts.showSummary(loc, 1), isFalse);
        }
        if (plugin is _Linux) {
          plugin.available = false;
          await expectLater(alerts.requestPermission(), throwsStateError);
        }
      },
    );
  }
}

class _Plugin extends FlutterLocalNotificationsPlatform {
  final shown = <int, String?>{};
  DidReceiveNotificationResponseCallback? callback;

  Future<bool> initialize({
    required Object settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  }) async {
    if (settings is DarwinInitializationSettings) {
      expect(settings.requestAlertPermission, isFalse);
    }
    callback = onDidReceiveNotificationResponse;
    return true;
  }

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    String? payload,
    Object? notificationDetails,
  }) async {
    expect(notificationDetails, isNotNull);
    shown[id] = payload;
  }

  // Desktop updates must never register OS schedules.
  @override
  Future<void> periodicallyShow({
    required int id,
    String? title,
    String? body,
    String? payload,
    required RepeatInterval repeatInterval,
    Object? notificationDetails,
  }) => fail('unexpected schedule');

  @override
  Future<void> periodicallyShowWithDuration({
    required int id,
    String? title,
    String? body,
    String? payload,
    required Duration repeatDurationInterval,
    Object? notificationDetails,
  }) => fail('unexpected schedule');

  @override
  Future<void> zonedSchedule({
    required int id,
    String? title,
    String? body,
    String? payload,
    required Object scheduledDate,
    DateTimeComponents? matchDateTimeComponents,
    Object? notificationDetails,
  }) => fail('unexpected schedule');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Windows extends _Plugin implements FlutterLocalNotificationsWindows {}

class _Mac extends _Plugin implements MacOSFlutterLocalNotificationsPlugin {
  bool allowed = true;
  @override
  Future<bool> requestPermissions({
    bool sound = false,
    bool alert = false,
    bool badge = false,
    bool provisional = false,
    bool critical = false,
    bool providesAppNotificationSettings = false,
  }) async => allowed && alert;

  @override
  Future<NotificationsEnabledOptions> checkPermissions() async =>
      NotificationsEnabledOptions(
        isEnabled: allowed,
        isAlertEnabled: allowed,
        isSoundEnabled: false,
        isBadgeEnabled: false,
        isProvisionalEnabled: false,
        isCriticalEnabled: false,
        isProvidesAppNotificationSettingsEnabled: false,
      );
}

class _Linux extends _Plugin implements LinuxFlutterLocalNotificationsPlugin {
  bool available = true;
  @override
  Future<LinuxServerCapabilities> getCapabilities() async {
    if (!available) throw StateError('offline');
    return const LinuxServerCapabilities(
      otherCapabilities: {},
      body: true,
      bodyHyperlinks: false,
      bodyImages: false,
      bodyMarkup: false,
      iconMulti: false,
      iconStatic: false,
      persistence: false,
      sound: false,
      actions: true,
      actionIcons: false,
    );
  }
}
