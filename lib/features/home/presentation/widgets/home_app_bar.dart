import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/presentation/widgets/package_search_bar.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key, required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: AppStyles.searchToolbarHeight,
      titleSpacing: 0,
      title: PackageSearchBar.launcher(onPressed: onSearch),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(AppStyles.searchToolbarHeight);
}
