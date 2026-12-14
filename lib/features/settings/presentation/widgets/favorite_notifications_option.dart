import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/notification_toggle.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class FavoriteNotificationsOption extends StatelessWidget {
  const FavoriteNotificationsOption({super.key, this.requestPermission});
  final Future<bool> Function()? requestPermission;
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<FavoritesCubit>();
    final state = cubit.state;
    return NotificationToggle(
      title: context.loc.favoriteNotificationSetting,
      value: state.packages == null ? null : state.notificationsEnabled,
      event: LogEvent.favoriteNotifications,
      save: cubit.setNotificationsEnabled,
      requestPermission: requestPermission,
    );
  }
}
