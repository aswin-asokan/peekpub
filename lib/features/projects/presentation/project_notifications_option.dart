import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class ProjectNotificationsOption extends StatefulWidget {
  const ProjectNotificationsOption({super.key});

  @override
  State<ProjectNotificationsOption> createState() =>
      _ProjectNotificationsOptionState();
}

class _ProjectNotificationsOptionState
    extends State<ProjectNotificationsOption> {
  late final _repository = context.read<ProjectsRepository>();
  late final _enabled = _repository.watchNotifications();
  bool _saving = false;

  Future<void> _change(bool enabled) async {
    setState(() => _saving = true);
    final logger = context.read<AppLogger>();
    try {
      final notifications = context.read<FavoriteNotifications>();
      if (enabled && !await notifications.requestPermission()) {
        if (mounted) _show(context.loc.favoriteNotificationDenied);
        logger.record(
          LogEvent.projectNotifications,
          LogOutcome.failed,
          failure: LogFailure.unavailable,
        );
        return;
      }
      await _repository.setNotifications(enabled);
      logger.record(LogEvent.projectNotifications, LogOutcome.succeeded);
    } catch (_) {
      logger.record(
        LogEvent.projectNotifications,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
      if (mounted) _show(context.loc.favoriteNotificationFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _show(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _enabled,
    builder: (context, snapshot) => SettingsToggle(
      icon: HugeIcons.strokeRoundedNotification01,
      title: context.loc.projectNotificationSetting,
      value: snapshot.data ?? false,
      onChanged: _saving || !snapshot.hasData ? null : _change,
    ),
  );
}
