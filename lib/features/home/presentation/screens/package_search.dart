import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/package_list_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_list_body.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_search_bar.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_search_style.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class PackageSearch extends StatefulWidget {
  const PackageSearch({super.key, required this.onPackageSelected});

  final ValueChanged<PackageInfo> onPackageSelected;

  @override
  State<PackageSearch> createState() => _PackageSearchState();
}

class _PackageSearchState extends State<PackageSearch> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PackageListBloc.search(context.read<PackageRepository>()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          toolbarHeight: AppStyles.searchToolbarHeight,
          titleSpacing: 0,
          title: Builder(
            builder: (context) => PackageSearchBar.field(
              controller: _searchController,
              onChanged: (query) => context.read<PackageListBloc>().add(
                PackageQueryChanged(query),
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: AppLayout(
            // Account for the list cards' own horizontal padding.
            childGutter: 2 * AppStyles.itemGap,
            child: BlocConsumer<PackageListBloc, PackageListState>(
              listenWhen: (previous, current) =>
                  previous.query != current.query,
              listener: (context, state) {
                if (_scrollController.hasClients) _scrollController.jumpTo(0);
              },
              builder: (context, state) {
                if (state.query.characters.length < 2) {
                  return const SizedBox.shrink();
                }
                final bloc = context.read<PackageListBloc>();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.packages.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppStyles.itemGap,
                          AppStyles.sectionGap,
                          AppStyles.itemGap,
                          AppStyles.smallGap,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(
                            context.loc.searchResults,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: PackageSearchStyle.foreground(context),
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: PackageListBody(
                        state: state,
                        scrollController: _scrollController,
                        onRefresh: () =>
                            bloc.add(const PackageListRefreshRequested()),
                        onLoadMore: () =>
                            bloc.add(const PackageListNextPageRequested()),
                        onPackageSelected: (package) {
                          FocusScope.of(context).unfocus();
                          widget.onPackageSelected(package);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
