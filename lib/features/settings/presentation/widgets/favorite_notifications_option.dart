import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class FavoriteNotificationsOption extends StatefulWidget {
  const FavoriteNotificationsOption({super.key});

  @override
  State<FavoriteNotificationsOption> createState() =>
      _FavoriteNotificationsOptionState();
}

class _FavoriteNotificationsOptionState
    extends State<FavoriteNotificationsOption> {
  bool _saving = false;

  Future<void> _setEnabled(bool enabled) async {
    if (_saving) return;
    setState(() => _saving = true);
    final cubit = context.read<FavoritesCubit>();
    final notifications = context.read<FavoriteNotifications>();
    final logger = context.read<AppLogger>();
    String? message;
    try {
      final granted = !enabled || await notifications.requestPermission();
      if (!mounted) return;
      if (!granted) {
        logger.record(
          LogEvent.favoriteNotifications,
          LogOutcome.failed,
          failure: LogFailure.unavailable,
        );
        message = context.loc.favoriteNotificationDenied;
      } else if (!await cubit.setNotificationsEnabled(enabled) && mounted) {
        message = context.loc.favoriteNotificationFailed;
      }
    } catch (_) {
      logger.record(
        LogEvent.favoriteNotifications,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
      if (mounted) message = context.loc.favoriteNotificationFailed;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted && message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FavoritesCubit>().state;
    final change = _saving || state.packages == null ? null : _setEnabled;
    return SettingsToggle(
      icon: HugeIcons.strokeRoundedNotification01,
      title: context.loc.favoriteNotificationSetting,
      value: state.notificationsEnabled,
      onChanged: change,
    );
  }
}
