import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:m3e_loading_indicator/m3e_loading_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorite_button.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/empty_state_message.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';
import 'package:trelza_peekpub/shared/widgets/package_update.dart';
import 'package:trelza_peekpub/shared/widgets/search_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/search_filter_chips.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key, required this.onPackageSelected});

  final ValueChanged<String> onPackageSelected;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _marking = <int>{};
  _FavoriteFilter _filter = _FavoriteFilter.all;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _resetList() {
    ListSelection.clear(context);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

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
    context.showMessage(message);
  }

  Future<void> _markUpdated(FavoritesCubit cubit, Favorite favorite) async {
    if (_marking.contains(favorite.id)) return;
    setState(() => _marking.add(favorite.id));
    final saved = await cubit.markUpdated(favorite);
    if (!mounted) return;
    setState(() => _marking.remove(favorite.id));
    if (!saved) {
      context.showMessage(context.loc.markPackageUpdatedFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<FavoritesCubit?>();
    final state = cubit?.state;
    final packages = state?.packages;
    final selected = ListSelection.maybeOf(context)?.value;
    final active = TickerMode.valuesOf(context).enabled;
    if (active &&
        selected != null &&
        packages != null &&
        !packages.any((item) => item.name == selected)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            TickerMode.valuesOf(context).enabled &&
            ModalRoute.isCurrentOf(context) == true &&
            ListSelection.maybeOf(context)?.value == selected) {
          ListSelection.clear(context);
        }
      });
    }
    final loc = context.loc;
    return Scaffold(
      appBar: SearchAppBar(
        context: context,
        search: ToolbarSearchField.local(
          hint: loc.favoriteSearch,
          controller: _search,
          onChanged: (_) {
            _resetList();
            setState(() {});
          },
        ),
        filters: packages == null
            ? null
            : _filterChips(context, packages.length),
      ),
      body: AppLayout(
        child: switch ((cubit, packages)) {
          (null, _) => EmptyStateMessage(
            message: loc.favoritesEmpty,
            style: context.textTheme.bodySmall,
          ),
          (final cubit?, null) when state!.loadFailed => Center(
            child: ErrorCard(
              error: loc.favoriteStorageFailed,
              onPress: cubit.reload,
              label: loc.retry,
            ),
          ),
          (_, null) => const Loading(),
          (final cubit?, final packages?) => _buildList(
            context,
            cubit,
            packages,
          ),
        },
      ),
    );
  }

  Widget _filterChips(BuildContext context, int count) {
    final loc = context.loc;
    return SearchFilterChips(
      labels: {
        _FavoriteFilter.all: loc.favoriteFilterAll(count),
        _FavoriteFilter.current: loc.packageUpToDate,
        _FavoriteFilter.update: loc.updatesAvailable,
      },
      selected: _filter,
      onSelected: (filter) {
        _resetList();
        setState(() => _filter = filter);
      },
    );
  }

  Widget _buildList(
    BuildContext context,
    FavoritesCubit cubit,
    List<Favorite> packages,
  ) {
    final loc = context.loc;
    final query = _search.text.trim().toLowerCase();
    final visible = packages.where((favorite) {
      return favorite.name.toLowerCase().contains(query) &&
          (_filter == _FavoriteFilter.all ||
              _filter == _FavoriteFilter.forPackage(favorite));
    }).toList();

    return M3EPullToRefreshIndicator(
      indicatorBuilder: (_, progress, refreshing) =>
          M3EContainedLoadingIndicator(
            progress: refreshing ? null : progress,
            semanticsLabel: loc.favoriteCheck,
          ),
      onRefresh: packages.isEmpty ? cubit.reload : () => _check(context, cubit),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            ...ScrollConfiguration.of(context).dragDevices,
            PointerDeviceKind.mouse,
          },
        ),
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateMessage(
                  style: context.textTheme.bodySmall,
                  message:
                      packages.isEmpty &&
                          query.isEmpty &&
                          _filter == _FavoriteFilter.all
                      ? loc.favoritesEmpty
                      : loc.favoriteNoMatches,
                ),
              )
            else
              SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final favorite = visible[index];
                  return SelectableRow(
                    value: favorite.name,
                    key: ValueKey(favorite.id),
                    child: _FavoriteCard(
                      favorite: favorite,
                      onOpen: () => widget.onPackageSelected(favorite.name),
                      onRemove: cubit.remove,
                      onMarkUpdated: _marking.contains(favorite.id)
                          ? null
                          : () => _markUpdated(cubit, favorite),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

enum _FavoriteFilter {
  all,
  current,
  update;

  static _FavoriteFilter? forPackage(Favorite favorite) {
    return switch (favoriteHasUpdate(
      favorite.savedVersion,
      favorite.latestVersion,
    )) {
      true => update,
      false => current,
      null => null,
    };
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.favorite,
    required this.onOpen,
    required this.onRemove,
    required this.onMarkUpdated,
  });

  final Favorite favorite;
  final VoidCallback onOpen;
  final Future<bool> Function(int) onRemove;
  final VoidCallback? onMarkUpdated;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;

    final latest = favorite.latestVersion;
    final lastChecked = favorite.lastCheckedAt;
    final status = _FavoriteFilter.forPackage(favorite);
    final versionLabel = status == _FavoriteFilter.update && latest != null
        ? 'v${favorite.savedVersion} \u2192 v$latest'
        : 'v${favorite.savedVersion}';
    final warning = packageMaintenanceWarning(
      publishedAt: favorite.publishedAt,
      discontinued: favorite.discontinued,
      now: DateTime.now(),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppStyles.itemGap),
      child: OutlinedCard(
        onTap: onOpen,
        padding: AppStyles.cardPadding,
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
          Wrap(
            spacing: AppStyles.smallGap,
            runSpacing: AppStyles.smallGap,
            children: [
              MetadataBadge(versionLabel),
              if (status != null)
                UpdateStatusBadge(hasUpdate: status == _FavoriteFilter.update),
              if (warning != null) PackageMaintenanceBadge(status: warning),
            ],
          ),
          if (lastChecked != null || status == _FavoriteFilter.update) ...[
            const Divider(),
            PackageUpdateFooter(
              dateLabel: lastChecked == null
                  ? null
                  : loc.lastChecked(context.formatShortDate(lastChecked)),
              showAction: status == _FavoriteFilter.update,
              onMarkUpdated: onMarkUpdated,
            ),
          ],
        ],
      ),
    );
  }
}
