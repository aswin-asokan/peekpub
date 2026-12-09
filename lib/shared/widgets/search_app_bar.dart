import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  SearchAppBar({
    super.key,
    required BuildContext context,
    required this.search,
    this.filters,
  }) : _filterHeight = filters == null
           ? 0
           : AppStyles.searchToolbarHeight -
                 AppStyles.smallGap +
                 MediaQuery.textScalerOf(context)
                     .scale(16)
                     .clamp(16, double.infinity) -
                 16;

  final Widget search;
  final Widget? filters;
  final double _filterHeight;

  @override
  Size get preferredSize =>
      Size.fromHeight(AppStyles.searchToolbarHeight + _filterHeight);

  @override
  Widget build(BuildContext context) {
    final filterRow = filters;
    return AppBar(
      toolbarHeight: AppStyles.searchToolbarHeight,
      titleSpacing: 0,
      centerTitle: true,
      excludeHeaderSemantics: true,
      automaticallyImplyLeading: false,
      title: search,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      bottom: filterRow == null
          ? null
          : PreferredSize(
              preferredSize: Size.fromHeight(_filterHeight),
              child: SizedBox(
                height: _filterHeight,
                child: AppLayout(
                  childGutter: AppStyles.itemGap,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: {
                        ...ScrollConfiguration.of(context).dragDevices,
                        PointerDeviceKind.mouse,
                      },
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(
                        AppStyles.itemGap,
                        0,
                        AppStyles.itemGap,
                        AppStyles.smallGap,
                      ),
                      child: Center(child: filterRow),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
