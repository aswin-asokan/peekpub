import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';

class NotificationToggle extends StatefulWidget {
  const NotificationToggle({
    super.key,
    required this.title,
    required this.value,
    required this.event,
    required this.save,
    this.requestPermission,
    this.saveAfterDisposal = false,
  });
  final String title;
  final bool? value;
  final LogEvent event;
  final Future<bool> Function(bool) save;
  final Future<bool> Function()? requestPermission;
  final bool saveAfterDisposal;
  @override
  State<NotificationToggle> createState() => _NotificationToggleState();
}

class _NotificationToggleState extends State<NotificationToggle> {
  bool _saving = false;

  Future<void> _change(bool enabled) async {
    if (_saving) return;
    setState(() => _saving = true);
    final logger = context.read<AppLogger>();
    final option = widget;
    var requesting = enabled;
    try {
      if (enabled) {
        final request =
            option.requestPermission ??
            context.read<FavoriteNotifications>().requestPermission;
        final granted = await request();
        requesting = false;
        if (!mounted && !option.saveAfterDisposal) return;
        if (!granted) {
          logger.record(
            option.event,
            LogOutcome.failed,
            failure: LogFailure.unavailable,
          );
          if (mounted) {
            context.showMessage(context.loc.favoriteNotificationDenied);
          }
          return;
        }
      }
      // Each owner logs its own persistence outcome. A false result is already logged.
      if (!await option.save(enabled) && mounted) {
        context.showMessage(context.loc.favoriteNotificationFailed);
      }
    } catch (_) {
      logger.record(
        option.event,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
      if (mounted) {
        context.showMessage(
          requesting
              ? context.loc.notificationsUnavailable
              : context.loc.favoriteNotificationFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SettingsToggle(
    icon: Symbols.notifications_rounded,
    title: widget.title,
    value: widget.value ?? false,
    onChanged: _saving || widget.value == null ? null : _change,
  );
}
