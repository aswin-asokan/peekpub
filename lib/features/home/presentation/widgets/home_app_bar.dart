import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.title,
    required this.searchController,
    required this.onRefresh,
    required this.onSettings,
  });

  final String title;
  final TextEditingController searchController;
  final VoidCallback onRefresh;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final searchBorder = AppStyles.searchBorder(colors.tertiary);

    return AppBar(
      title: Row(
        children: [
          Image.asset(
            'assets/logo/logo.png',
            height: AppStyles.toolbarLogoHeight,
          ),
          const SizedBox(width: AppStyles.itemGap),
          Flexible(child: Text(title, style: context.textTheme.titleLarge)),
        ],
      ),
      backgroundColor: colors.surface,
      actions: [
        IconButton(
          onPressed: onRefresh,
          icon: const Icon(Icons.replay_outlined),
        ),
        IconButton(onPressed: onSettings, icon: const Icon(Icons.settings)),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(AppStyles.searchAreaHeight),
        child: AppLayout(
          compactGutter: AppStyles.rowGap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppStyles.itemGap),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: searchController,
              builder: (context, value, _) => TextField(
                controller: searchController,
                style: context.textTheme.bodyMedium,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: colors.tertiary,
                  contentPadding: const EdgeInsets.all(AppStyles.inputInset),
                  prefixIcon: Icon(Icons.search, color: colors.onTertiary),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            searchController.clear();
                            FocusScope.of(context).unfocus();
                          },
                          icon: Icon(
                            Icons.cancel_outlined,
                            color: colors.onTertiary,
                          ),
                        ),
                  hintStyle: context.textTheme.bodyMedium,
                  hintText: context.loc.search,
                  focusedBorder: searchBorder,
                  enabledBorder: searchBorder,
                  border: OutlineInputBorder(
                    borderRadius: searchBorder.borderRadius,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppStyles.homeAppBarHeight);
}
