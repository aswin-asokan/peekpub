import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/package_list_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_category_chips.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_list_body.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/search_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

class Home extends StatelessWidget {
  const Home({
    super.key,
    required this.onPackageSelected,
    required this.onSearch,
  });

  final ValueChanged<PackageInfo> onPackageSelected;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PackageListBloc.browse(context.read<PackageRepository>())
            ..add(const PackageListStarted()),
      child: _HomeView(
        onPackageSelected: onPackageSelected,
        onSearch: onSearch,
      ),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView({required this.onPackageSelected, required this.onSearch});

  final ValueChanged<PackageInfo> onPackageSelected;
  final VoidCallback onSearch;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _scrollController = ScrollController();
  bool _isPullRefreshing = false;

  void _refresh() {
    context.read<PackageListBloc>().add(const PackageListRefreshRequested());
  }

  Future<void> _pullToRefresh() async {
    setState(() => _isPullRefreshing = true);
    try {
      await context.read<PackageListBloc>().refresh();
    } finally {
      if (mounted) setState(() => _isPullRefreshing = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SearchAppBar(
        context: context,
        search: ToolbarSearchField.launcher(onPressed: widget.onSearch),
        filters: PackageCategoryChips(
          selected: context.select(
            (PackageListBloc bloc) => bloc.state.category!,
          ),
          onSelected: (category) => context.read<PackageListBloc>().add(
            PackageCategoryChanged(category),
          ),
        ),
      ),
      body: BlocConsumer<PackageListBloc, PackageListState>(
        listenWhen: (previous, current) =>
            previous.category != current.category,
        listener: (context, state) {
          ListSelection.clear(context);
          if (_scrollController.hasClients) _scrollController.jumpTo(0);
        },
        builder: (context, state) => AppLayout(
          childGutter: AppStyles.itemGap,
          child: PackageListBody(
            state: state,
            scrollController: _scrollController,
            onRefresh: _refresh,
            onPullRefresh: _pullToRefresh,
            isPullRefreshing: _isPullRefreshing,
            firstCardTopPadding: 0,
            onLoadMore: () => context.read<PackageListBloc>().add(
              const PackageListNextPageRequested(),
            ),
            onPackageSelected: widget.onPackageSelected,
          ),
        ),
      ),
    );
  }
}
