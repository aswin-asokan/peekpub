import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorite_button.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';
import 'package:trelza_peekpub/features/package_page/presentation/cubit/package_details_cubit.dart';
import 'package:trelza_peekpub/features/package_page/presentation/cubit/package_details_state.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/package_details_content.dart';
import 'package:trelza_peekpub/features/projects/presentation/add_to_projects_button.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/widgets/app_pull_to_refresh.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';

class PackagePage extends StatelessWidget {
  const PackagePage({
    super.key,
    required this.packageName,
    this.packageVersion,
    this.packageDescription,
  });

  final String packageName;
  final String? packageVersion;
  final String? packageDescription;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PackageDetailsCubit(
        context.read<PackageDetailsRepository>(),
        packageName,
        fetchScore: context.read<FetchPackageScore?>(),
      ),
      child: Scaffold(
        appBar: DetailAppBar(
          title: Text(context.loc.packagePageTitle),
          actions: [
            Builder(
              builder: (context) {
                final cubit = context.watch<PackageDetailsCubit>();
                final state = cubit.state;
                if (state is! PackageDetailsLoaded) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  tooltip: context.loc.refreshPackage,
                  onPressed: state.refreshing ? null : cubit.refresh,
                  icon: const Icon(Symbols.refresh_rounded),
                );
              },
            ),
            Builder(
              builder: (context) {
                final state = context.watch<PackageDetailsCubit>().state;
                final details = state is PackageDetailsLoaded
                    ? state.details
                    : null;
                return AddToProjectsButton(
                  package: packageName,
                  version: details?.version ?? packageVersion,
                );
              },
            ),
            Builder(
              builder: (context) {
                final favorites = context.watch<FavoritesCubit?>();
                final packages = favorites?.state.packages;
                if (favorites == null || packages == null) {
                  return const SizedBox.shrink();
                }
                final state = context.watch<PackageDetailsCubit>().state;
                final details = state is PackageDetailsLoaded
                    ? state.details
                    : null;
                final version = details?.version;
                final saved = packages
                    .where((entry) => entry.name == packageName)
                    .firstOrNull;
                final canAdd =
                    version != null &&
                    parsePubVersion(version) != null &&
                    SavedPackage.isValidName(packageName);
                return FavoriteButton(
                  name: packageName,
                  favoriteId: saved?.id,
                  onRemove: favorites.remove,
                  onAdd: canAdd
                      ? () => favorites.add(
                          packageName,
                          version,
                          stableRelease: details?.stableRelease,
                        )
                      : null,
                );
              },
            ),
          ],
        ),
        body: BlocConsumer<PackageDetailsCubit, PackageDetailsState>(
          listener: (context, state) {
            if (state is PackageDetailsLoaded && state.refreshFailed) {
              context.showMessage(context.loc.packageRefreshFailed);
            }
          },
          builder: (context, state) => AppLayout(
            child: switch (state) {
              PackageDetailsLoading() => const Loading(),
              PackageDetailsFailed() => Center(
                child: SingleChildScrollView(
                  child: ErrorCard(
                    error: context.loc.error,
                    onPress: () => context.pop(),
                    label: context.loc.goBack,
                  ),
                ),
              ),
              PackageDetailsLoaded(:final details, :final score) =>
                AppPullToRefresh(
                  onRefresh: context.read<PackageDetailsCubit>().refresh,
                  child: PackageDetailsContent(
                    packageName: packageName,
                    packageVersion:
                        details.version ??
                        packageVersion ??
                        context.loc.notavailable,
                    packageDescription:
                        details.description ?? packageDescription ?? '',
                    details: details,
                    score: score,
                  ),
                ),
            },
          ),
        ),
      ),
    );
  }
}
