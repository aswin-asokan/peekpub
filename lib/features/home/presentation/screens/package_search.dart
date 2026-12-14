import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/package_list_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_list_body.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/search_toolbar_style.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/search_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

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
        appBar: SearchAppBar(
          context: context,
          search: Builder(
            builder: (context) => ToolbarSearchField.route(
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
                ListSelection.clear(context);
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
                              color: SearchToolbarStyle.foreground(context),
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
