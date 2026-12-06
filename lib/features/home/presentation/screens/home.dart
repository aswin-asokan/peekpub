import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/home_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/home_app_bar.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_list_body.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class Home extends StatelessWidget {
  const Home({
    super.key,
    required this.onPackageSelected,
    required this.onSettings,
  });

  final ValueChanged<PackageInfo> onPackageSelected;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HomeBloc(context.read<PackageRepository>())..add(const HomeStarted()),
      child: _HomeView(
        onPackageSelected: onPackageSelected,
        onSettings: onSettings,
      ),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView({required this.onPackageSelected, required this.onSettings});

  final ValueChanged<PackageInfo> onPackageSelected;
  final VoidCallback onSettings;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    context.read<HomeBloc>().add(HomeQueryChanged(_searchController.text));
  }

  void _refresh() {
    context.read<HomeBloc>().add(const HomeRefreshRequested());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(
        title: context.loc.home,
        searchController: _searchController,
        onRefresh: _refresh,
        onSettings: widget.onSettings,
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) => AppLayout(
          childGutter: AppStyles.itemGap,
          child: PackageListBody(
            state: state,
            scrollController: _scrollController,
            onRefresh: _refresh,
            onLoadMore: () =>
                context.read<HomeBloc>().add(const HomeNextPageRequested()),
            onPackageSelected: widget.onPackageSelected,
          ),
        ),
      ),
    );
  }
}
