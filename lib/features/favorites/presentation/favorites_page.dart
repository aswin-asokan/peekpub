import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:trelza_peekpub/shared/widgets/app_pull_to_refresh.dart';
import 'package:trelza_peekpub/shared/widgets/empty_state_message.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';
import 'package:trelza_peekpub/shared/widgets/package_maintenance_badge.dart';
import 'package:trelza_peekpub/shared/widgets/package_update.dart';
import 'package:trelza_peekpub/shared/widgets/search_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/search_filter_chips.dart';
import 'package:trelza_peekpub/shared/widgets/search_results_header.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({
    super.key,
    required this.onPackageSelected,
    this.onSearch,
    this.initialFilter = FavoriteFilter.all,
  });

  final ValueChanged<FavoriteFilter>? onSearch;
  final FavoriteFilter initialFilter;
  bool get searching => onSearch == null;

  final ValueChanged<String> onPackageSelected;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _marking = <int>{};
  late FavoriteFilter _filter = widget.initialFilter;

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
        search: !widget.searching
            ? ToolbarSearchField.launcher(
                hint: loc.favoriteSearch,
                onPressed: () => widget.onSearch!(_filter),
              )
            : ToolbarSearchField.route(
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
      body: widget.searching && _search.text.trim().characters.length < 2
          ? const SizedBox.shrink()
          : AppLayout(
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
        FavoriteFilter.all: loc.favoriteFilterAll(count),
        FavoriteFilter.current: loc.packageUpToDate,
        FavoriteFilter.update: loc.updatesAvailable,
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
          (_filter == FavoriteFilter.all ||
              _filter == FavoriteFilter.forPackage(favorite));
    }).toList();

    return AppPullToRefresh(
      onRefresh: packages.isEmpty ? cubit.reload : () => _check(context, cubit),
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (widget.searching && visible.isNotEmpty)
            const SliverToBoxAdapter(child: SearchResultsHeader()),
          if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateMessage(
                style: context.textTheme.bodySmall,
                message:
                    packages.isEmpty &&
                        query.isEmpty &&
                        _filter == FavoriteFilter.all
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
                    onOpen: () {
                      FocusScope.of(context).unfocus();
                      widget.onPackageSelected(favorite.name);
                    },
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
    );
  }
}

enum FavoriteFilter {
  all,
  current,
  update;

  static FavoriteFilter? forPackage(Favorite favorite) {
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
    final status = FavoriteFilter.forPackage(favorite);
    final versionLabel = status == FavoriteFilter.update && latest != null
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
                UpdateStatusBadge(hasUpdate: status == FavoriteFilter.update),
              if (warning != null) PackageMaintenanceBadge(status: warning),
            ],
          ),
          if (lastChecked != null || status == FavoriteFilter.update) ...[
            const Divider(),
            PackageUpdateFooter(
              dateLabel: lastChecked == null
                  ? null
                  : loc.lastChecked(context.formatShortDate(lastChecked)),
              showAction: status == FavoriteFilter.update,
              onMarkUpdated: onMarkUpdated,
            ),
          ],
        ],
      ),
    );
  }
}
