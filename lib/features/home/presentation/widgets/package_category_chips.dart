import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/widgets/search_filter_chips.dart';

class PackageCategoryChips extends StatelessWidget {
  const PackageCategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PackageCategory selected;
  final ValueChanged<PackageCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels = {
      PackageCategory.latest: context.loc.categoryLatest,
      PackageCategory.flutterFavorites: context.loc.categoryFlutterFavorites,
      PackageCategory.trending: context.loc.categoryTrending,
      PackageCategory.topFlutter: context.loc.categoryTopFlutter,
      PackageCategory.topDart: context.loc.categoryTopDart,
    };
    return SearchFilterChips(
      labels: labels,
      selected: selected,
      onSelected: onSelected,
    );
  }
}
