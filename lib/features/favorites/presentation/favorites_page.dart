import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorite_button.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/custom_container.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.onPackageSelected});

  final ValueChanged<String> onPackageSelected;

  Future<void> _check(BuildContext context, FavoritesCubit cubit) async {
    final result = await cubit.check(force: true);
    if (!context.mounted) return;
    final loc = context.loc;
    final message = switch (result) {
      FavoriteCheckOutcome.complete => loc.favoriteCheckComplete,
      FavoriteCheckOutcome.partial => loc.favoriteCheckPartial,
      FavoriteCheckOutcome.busy => loc.favoriteCheckBusy,
      FavoriteCheckOutcome.failed => loc.favoriteCheckFailed,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<FavoritesCubit?>();
    final state = cubit?.state;
    final packages = state?.packages;
    final loc = context.loc;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.favorites),
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
      ),
      body: AppLayout(
        childGutter: AppStyles.itemGap,
        child: switch ((cubit, packages)) {
          (null, _) => const _EmptyFavorites(),
          (final cubit?, null) when state!.loadFailed => Center(
            child: ErrorCard(
              error: loc.favoriteStorageFailed,
              onPress: cubit.reload,
              label: loc.retry,
            ),
          ),
          (_, null) => const Loading(),
          (final cubit?, final packages?) => RefreshIndicator(
            semanticsLabel: loc.favoriteCheck,
            onRefresh: packages.isEmpty
                ? cubit.reload
                : () => _check(context, cubit),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  ...ScrollConfiguration.of(context).dragDevices,
                  PointerDeviceKind.mouse,
                },
              ),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (packages.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyFavorites(),
                    )
                  else
                    SliverList.builder(
                      itemCount: packages.length,
                      itemBuilder: (context, index) {
                        final favorite = packages[index];
                        return _FavoriteCard(
                          key: ValueKey(favorite.id),
                          favorite: favorite,
                          onOpen: () => onPackageSelected(favorite.name),
                          onRemove: cubit.remove,
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        },
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppStyles.feedbackInset),
      child: Text(
        context.loc.favoritesEmpty,
        style: context.textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    super.key,
    required this.favorite,
    required this.onOpen,
    required this.onRemove,
  });

  final Favorite favorite;
  final VoidCallback onOpen;
  final Future<bool> Function(int) onRemove;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final latest = favorite.latestVersion;
    final metadataStyle = context.textTheme.bodySmall;

    return Padding(
      padding: const EdgeInsets.all(AppStyles.itemGap),
      child: GestureDetector(
        onTap: onOpen,
        child: CustomContainer(
          spacing: AppStyles.smallGap,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    favorite.name,
                    style: context.textTheme.titleMedium,
                  ),
                ),
                FavoriteButton(
                  name: favorite.name,
                  favoriteId: favorite.id,
                  onRemove: onRemove,
                ),
              ],
            ),
            Text(
              loc.favoriteSavedVersion(favorite.savedVersion),
              style: metadataStyle,
            ),
            if (latest != null)
              Text(loc.favoriteLatestVersion(latest), style: metadataStyle),
            if (isNewerPubVersion(latest, favorite.savedVersion))
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppStyles.badgeInset,
                  horizontal: AppStyles.itemGap,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.primary,
                  borderRadius: BorderRadius.circular(AppStyles.cardRadius),
                ),
                child: Text(
                  loc.favoriteUpdateAvailable,
                  style: context.textTheme.labelSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
