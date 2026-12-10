import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/projects/presentation/projects_page.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';
import 'package:trelza_peekpub/features/settings/presentation/widgets/settings_options.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class AppDataOptions extends StatefulWidget {
  const AppDataOptions({
    super.key,
    required this.transfer,
    required this.favorites,
  });

  final AppDataTransfer transfer;
  final FavoritesCubit favorites;

  @override
  State<AppDataOptions> createState() => _AppDataOptionsState();
}

class _AppDataOptionsState extends State<AppDataOptions> {
  bool _busy = false;

  Future<void> _export() async {
    if (_busy) return;
    setState(() => _busy = true);
    final status = await widget.transfer.exportData(context.loc.exportData);
    if (!mounted) return;
    setState(() => _busy = false);
    _feedback(switch (status) {
      DataTransferStatus.done => context.loc.dataExported,
      DataTransferStatus.downloadStarted => context.loc.dataDownloadStarted,
      DataTransferStatus.cancelled => null,
      _ => context.loc.dataExportFailed,
    });
  }

  Future<void> _import() async {
    if (_busy) return;
    setState(() => _busy = true);
    final favorites = widget.favorites;
    final refreshProjects = context.read<RefreshProjectMetadata?>();
    final result = await widget.transfer.importData(context.loc.importData);
    if (result.status == DataTransferStatus.done) {
      if (!favorites.isClosed) {
        await favorites.reload();
        if (result.added > 0 && !favorites.isClosed) {
          unawaited(favorites.check());
        }
      }
      if (result.added > 0 && refreshProjects != null) {
        unawaited(refreshProjects(force: false));
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _feedback(switch (result.status) {
      DataTransferStatus.done => context.loc.dataImported(
        result.added,
        result.skipped,
      ),
      DataTransferStatus.cancelled => null,
      DataTransferStatus.invalid => context.loc.dataInvalid,
      _ => context.loc.dataImportFailed,
    });
  }

  void _feedback(String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppStyles.settingsGroupGap,
    children: [
      SettingsOptions(
        icon: HugeIcons.strokeRoundedUpload01,
        title: context.loc.importData,
        onTap: _busy ? null : _import,
      ),
      SettingsOptions(
        icon: HugeIcons.strokeRoundedDownload01,
        title: context.loc.exportData,
        onTap: _busy ? null : _export,
      ),
    ],
  );
}
