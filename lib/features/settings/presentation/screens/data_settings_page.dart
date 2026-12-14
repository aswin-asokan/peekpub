import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/logging/log_exporter.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/app_data_options.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/export_logs_option.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';

class DataSettingsPage extends StatelessWidget {
  const DataSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final logger = context.read<AppLogger?>();
    final favorites = context.read<FavoritesCubit?>();
    final transfer = context.read<AppDataTransfer?>();
    return Scaffold(
      appBar: DetailAppBar(title: Text(context.loc.dataAndBackup)),
      body: AppLayout(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppStyles.itemGap),
            child: Column(
              spacing: AppStyles.sectionGap,
              children: [
                if (logger != null || (favorites != null && transfer != null))
                  CustomContainer(
                    spacing: AppStyles.settingsGroupGap,
                    children: [
                      if (logger != null)
                        ExportLogsOption(exporter: LogExporter(logger)),
                      if (favorites != null && transfer != null)
                        AppDataOptions(
                          transfer: transfer,
                          favorites: favorites,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
