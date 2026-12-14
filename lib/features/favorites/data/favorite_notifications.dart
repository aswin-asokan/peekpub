import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:trelza_peekpub/core/platform.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

bool get supportsFavoriteNotifications => isDesktop || supportsBackgroundChecks;

bool get supportsBackgroundChecks =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

final class FavoriteNotifications {
  static const _summaryId = 401;
  static const _channelId = 'favorite_package_updates';
  static const _payload = 'favorites';
  static const _projectPayload = 'projects';
  static const _projectChannelId = 'project_package_updates';
  static const _projectSummaryId = 402;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;
  VoidCallback? _onOpen;
  VoidCallback? _onOpenProjects;

  Future<void> initialize({
    VoidCallback? onOpen,
    VoidCallback? onOpenProjects,
  }) async {
    if (onOpen != null) _onOpen = onOpen;
    if (onOpenProjects != null) _onOpenProjects = onOpenProjects;
    final initializing = _initializing ??= _initialize();
    try {
      await initializing;
    } catch (_) {
      if (identical(initializing, _initializing)) _initializing = null;
      rethrow;
    }
  }

  static const _darwin = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  Future<void> _initialize() async {
    final result = await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_favorite_update'),
        iOS: _darwin,
        macOS: _darwin,
        linux: LinuxInitializationSettings(
          defaultActionName: 'Open PeekPub',
          defaultIcon: AssetsLinuxIcon('assets/logo/logo.png'),
        ),
        windows: const WindowsInitializationSettings(
          appName: 'Trelza PeekPub',
          appUserModelId: 'Trelza.PeekPub',
          guid: 'a438ca44-ac6e-4217-bd2d-0a27ffdf1ab4',
        ),
      ),
      onDidReceiveNotificationResponse: (response) => _open(response.payload),
    );
    // On Apple platforms the result reports the permission request. Both
    // plugins return false after registering when all prompts are deferred.
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (result == null || (!apple && !result)) {
      throw StateError('Unable to initialize notifications');
    }
  }

  Future<void> openLaunchNotification() async {
    // Windows delivers cold starts through the same callback as warm clicks.
    if (defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows) {
      return;
    }
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      _open(launch?.notificationResponse?.payload);
    }
  }

  void _open(String? payload) {
    if (payload == _payload) _onOpen?.call();
    if (payload == _projectPayload) _onOpenProjects?.call();
  }

  MacOSFlutterLocalNotificationsPlugin? get _mac => _plugin
      .resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin
      >();

  Future<bool> _linuxAvailable() async {
    final linux = _plugin
        .resolvePlatformSpecificImplementation<
          LinuxFlutterLocalNotificationsPlugin
        >();
    if (linux == null) throw StateError('Missing notification service');
    // Reading capabilities also verifies that the session daemon responds.
    await linux.getCapabilities().timeout(const Duration(seconds: 5));
    return true;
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
      TargetPlatform.macOS =>
        await _mac?.requestPermissions(alert: true, sound: true) == true,
      TargetPlatform.linux => await _linuxAvailable(),
      // Windows has no runtime permission prompt. Initialization registers the toast app.
      TargetPlatform.windows => true,
      _ => false,
    };
  }

  Future<bool> _permissionGranted(String channelId) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      if (await _android?.areNotificationsEnabled() != true) return false;
      final channels = await _android?.getNotificationChannels();
      final channel = channels
          ?.where((channel) => channel.id == channelId)
          .firstOrNull;
      return channel?.importance != Importance.none;
    }
    if (defaultTargetPlatform == TargetPlatform.linux) return _linuxAvailable();
    if (defaultTargetPlatform == TargetPlatform.windows) return true;
    final permissions = defaultTargetPlatform == TargetPlatform.macOS
        ? await _mac?.checkPermissions()
        : await _ios?.checkPermissions();
    return permissions?.isEnabled == true &&
        permissions?.isAlertEnabled == true;
  }

  Future<bool> showSummary(
    AppLocalizations loc,
    int count, {
    bool projects = false,
  }) async {
    final channelId = projects ? _projectChannelId : _channelId;
    final title = projects
        ? loc.projectNotificationTitle
        : loc.favoriteNotificationTitle;
    final body = projects
        ? loc.projectNotificationBody(count)
        : loc.favoriteNotificationBody(count);
    await initialize();
    if (!await _permissionGranted(channelId)) return false;
    await _plugin.show(
      id: projects ? _projectSummaryId : _summaryId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          title,
          importance: Importance.defaultImportance,
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
        linux: const LinuxNotificationDetails(),
        windows: const WindowsNotificationDetails(),
      ),
      payload: projects ? _projectPayload : _payload,
    );
    return true;
  }
}
