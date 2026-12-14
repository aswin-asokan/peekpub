import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/notification_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class ProjectNotificationsOption extends StatefulWidget {
  const ProjectNotificationsOption({super.key, this.requestPermission});
  final Future<bool> Function()? requestPermission;

  @override
  State<ProjectNotificationsOption> createState() =>
      _ProjectNotificationsOptionState();
}

class _ProjectNotificationsOptionState
    extends State<ProjectNotificationsOption> {
  late final _repository = context.read<ProjectsRepository>();
  late final _enabled = _repository.watchNotifications();

  @override
  Widget build(BuildContext context) {
    final logger = context.read<AppLogger>();
    return StreamBuilder(
      stream: _enabled,
      builder: (context, snapshot) => NotificationToggle(
        title: context.loc.projectNotificationSetting,
        value: snapshot.data,
        event: LogEvent.projectNotifications,
        requestPermission: widget.requestPermission,
        saveAfterDisposal: true,
        save: (enabled) async {
          await _repository.setNotifications(enabled);
          logger.record(LogEvent.projectNotifications, LogOutcome.succeeded);
          return true;
        },
      ),
    );
  }
}
