import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/home_bloc.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/list_card.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/list_end.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/search_not_found.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';

class PackageListBody extends StatelessWidget {
  const PackageListBody({
    super.key,
    required this.state,
    required this.scrollController,
    required this.onRefresh,
    required this.onPackageSelected,
  });

  final HomeState state;
  final ScrollController scrollController;
  final VoidCallback onRefresh;
  final ValueChanged<PackageInfo> onPackageSelected;

  @override
  Widget build(BuildContext context) {
    final packages = state.packages;
    final error = state.error;
    if (packages.isEmpty && !state.isLoading) {
      if (error != null) {
        return Align(
          alignment: Alignment.topCenter,
          child: ErrorCard(error: error, onPress: onRefresh),
        );
      }
      if (state.query.isNotEmpty) return SearchNotFound(query: state.query);
    }

    final Widget? footer = state.isLoading
        ? const Loading()
        : !state.hasMore && packages.isNotEmpty && error == null
        ? ListEnd(query: state.query)
        : null;

    return ListView.builder(
      controller: scrollController,
      itemCount: packages.length + (footer == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == packages.length) return footer;
        final package = packages[index];
        final description = package.description;
        return ListCard(
          name: package.name,
          description: description == null || description.isEmpty
              ? 'no description'
              : description,
          version: package.latestVersion,
          onPress: () => onPackageSelected(package),
        );
      },
    );
  }
}
