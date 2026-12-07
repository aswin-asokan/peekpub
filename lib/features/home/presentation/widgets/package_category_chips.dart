import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_search_style.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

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
    final background = PackageSearchStyle.background(context);
    final foreground = PackageSearchStyle.foreground(context);
    final labels = {
      PackageCategory.latest: context.loc.categoryLatest,
      PackageCategory.flutterFavorites: context.loc.categoryFlutterFavorites,
      PackageCategory.trending: context.loc.categoryTrending,
      PackageCategory.topFlutter: context.loc.categoryTopFlutter,
      PackageCategory.topDart: context.loc.categoryTopDart,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppStyles.itemGap),
      child: Row(
        spacing: AppStyles.smallGap,
        children: [
          for (final category in PackageCategory.values)
            ChoiceChip(
              key: ValueKey(category),
              label: Text(labels[category]!),
              labelStyle: TextStyle(
                color: selected == category ? background : foreground,
              ),
              backgroundColor: background,
              selectedColor: foreground,
              side: BorderSide.none,
              showCheckmark: true,
              checkmarkColor: background,
              selected: selected == category,
              onSelected: (_) => onSelected(category),
            ),
        ],
      ),
    );
  }
}
