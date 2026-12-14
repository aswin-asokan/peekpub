import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/platform.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_notifications_option.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/favorite_notifications_option.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DetailAppBar(title: Text(context.loc.notificationSettings)),
      body: AppLayout(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: AppStyles.itemGap),
          child: CustomContainer(
            spacing: AppStyles.settingsGroupGap,
            children: [
              if (context.read<ProjectsRepository?>() != null)
                const ProjectNotificationsOption(),
              const FavoriteNotificationsOption(),
              if (isDesktop)
                Text(
                  context.loc.desktopChecks,
                  style: context.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
