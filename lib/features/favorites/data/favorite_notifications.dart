import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

bool get supportsFavoriteNotifications =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

final class FavoriteNotifications {
  static const _summaryId = 401;
  static const _channelId = 'favorite_package_updates';
  static const _payload = 'favorites';
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;
  VoidCallback? _onOpen;

  Future<void> initialize({VoidCallback? onOpen}) async {
    if (onOpen != null) _onOpen = onOpen;
    final initializing = _initializing ??= _initialize();
    try {
      await initializing;
    } catch (_) {
      if (identical(initializing, _initializing)) _initializing = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    final success = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_favorite_update'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == _payload) _onOpen?.call();
      },
    );
    if (success != true) throw StateError('Unable to initialize notifications');
  }

  Future<bool> launchedFromSummary() async {
    final launch = await _plugin.getNotificationAppLaunchDetails();
    return launch?.didNotificationLaunchApp == true &&
        launch?.notificationResponse?.payload == _payload;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<bool> requestPermission() async {
    await initialize();
    return switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        await _android?.requestNotificationsPermission() == true,
      TargetPlatform.iOS =>
        await _ios?.requestPermissions(alert: true, sound: true) == true,
      _ => false,
    };
  }

  Future<bool> _permissionGranted() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      if (await _android?.areNotificationsEnabled() != true) return false;
      final channels = await _android?.getNotificationChannels();
      final channel = channels
          ?.where((channel) => channel.id == _channelId)
          .firstOrNull;
      return channel?.importance != Importance.none;
    }
    final permissions = await _ios?.checkPermissions();
    return permissions?.isEnabled == true &&
        permissions?.isAlertEnabled == true;
  }

  Future<bool> showSummary(AppLocalizations loc, int count) async {
    await initialize();
    if (!await _permissionGranted()) return false;
    await _plugin.show(
      id: _summaryId,
      title: loc.favoriteNotificationTitle,
      body: loc.favoriteNotificationBody(count),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          loc.favoriteNotificationTitle,
          importance: Importance.defaultImportance,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: _payload,
    );
    return true;
  }
}
