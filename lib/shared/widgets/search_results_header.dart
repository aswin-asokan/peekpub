import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/search_toolbar_style.dart';

class SearchResultsHeader extends StatelessWidget {
  const SearchResultsHeader({super.key});

  @override
  Widget build(BuildContext context) => Padding(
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
  );
}
