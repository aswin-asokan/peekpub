import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/home_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/home_app_bar.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_list_body.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HomeBloc(context.read<PackageRepository>())..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter <= 200) {
      context.read<HomeBloc>().add(const HomeNextPageRequested());
    }
  }

  void _onSearchChanged() {
    context.read<HomeBloc>().add(HomeQueryChanged(_searchController.text));
  }

  void _refresh() {
    context.read<HomeBloc>().add(const HomeRefreshRequested());
  }

  void _openPackage(PackageInfo package) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PackagePage(
          packageName: package.name,
          packageVersion: package.latestVersion,
          packageDescription: package.description ?? '',
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const Settings()));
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
        onSettings: _openSettings,
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) => PackageListBody(
          state: state,
          scrollController: _scrollController,
          onRefresh: _refresh,
          onPackageSelected: _openPackage,
        ),
      ),
    );
  }
}
