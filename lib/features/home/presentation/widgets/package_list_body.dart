import 'package:m3e_loading_indicator/m3e_loading_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/package_list_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/list_card.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/list_end.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/search_not_found.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/empty_state_message.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';

class PackageListBody extends StatelessWidget {
  const PackageListBody({
    super.key,
    required this.state,
    required this.scrollController,
    required this.onRefresh,
    this.onPullRefresh,
    this.isPullRefreshing = false,
    this.firstCardTopPadding = AppStyles.itemGap,
    required this.onLoadMore,
    required this.onPackageSelected,
  });

  final PackageListState state;
  final ScrollController scrollController;
  final VoidCallback onRefresh;
  final Future<void> Function()? onPullRefresh;
  final bool isPullRefreshing;
  final double firstCardTopPadding;
  final VoidCallback onLoadMore;
  final ValueChanged<PackageInfo> onPackageSelected;

  @override
  Widget build(BuildContext context) {
    final pullRefresh = onPullRefresh;
    if (pullRefresh == null) return _buildList(context, null);

    return M3EPullToRefreshIndicator(
      onRefresh: pullRefresh,
      child: _buildList(context, const AlwaysScrollableScrollPhysics()),
    );
  }

  Widget _buildList(BuildContext context, ScrollPhysics? physics) {
    final packages = state.packages;
    final error = state.error;
    if (packages.isEmpty && !state.isLoading && !state.hasMore) {
      if (error != null) {
        return SingleChildScrollView(
          controller: scrollController,
          physics: physics,
          child: ErrorCard(
            error: error,
            onPress: onRefresh,
            label: context.loc.retry,
          ),
        );
      }
      if (state.query.isEmpty) {
        return CustomScrollView(
          controller: scrollController,
          physics: physics,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateMessage(message: context.loc.categoryEmpty),
            ),
          ],
        );
      }
      if (state.query.isNotEmpty) {
        return Center(
          child: SingleChildScrollView(
            child: SearchNotFound(query: state.query),
          ),
        );
      }
    }

    final Widget? footer;
    if (state.isLoading) {
      footer = null;
    } else if (state.hasMore) {
      footer = Padding(
        padding: const EdgeInsets.all(AppStyles.feedbackInset),
        child: Column(
          children: [
            if (error != null)
              Text(
                context.loc.loadMoreFailed,
                style: context.textTheme.bodySmall,
              ),
            TextButton(
              onPressed: onLoadMore,
              child: Text(
                error == null ? context.loc.loadMore : context.loc.retry,
              ),
            ),
          ],
        ),
      );
    } else {
      footer = packages.isEmpty ? null : ListEnd(query: state.query);
    }

    final list = ListView.builder(
      controller: scrollController,
      physics: physics,
      itemCount: packages.length + (footer == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == packages.length) return footer;
        final package = packages[index];
        final description = package.description;
        return SelectableRow(
          value: package.name,
          child: ListCard(
            name: package.name,
            description: description == null || description.isEmpty
                ? context.loc.noDescription
                : description,
            version: package.latestVersion,
            publishedAt: package.publishedAt,
            isDiscontinued: package.isDiscontinued,
            topPadding: index == 0 ? firstCardTopPadding : AppStyles.itemGap,
            onPress: () => onPackageSelected(package),
          ),
        );
      },
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        list,
        if (state.isLoading && !isPullRefreshing)
          const IgnorePointer(child: Loading()),
      ],
    );
  }
}
