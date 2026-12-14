import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

/// AppBar for detail screens that aligns its controls with [AppLayout] and
/// defaults to a close button in split-pane mode.
class DetailAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DetailAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle,
    this.titleSpacing,
    this.toolbarHeight,
    this.onClose,
    this.showBackButton = false,
  });

  final Widget title;
  final List<Widget>? actions;
  final bool? centerTitle;
  final double? titleSpacing;
  final double? toolbarHeight;
  final VoidCallback? onClose;
  final bool showBackButton;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final split = PaneMode.isSplit(context);
    if (!split) {
      return AppBar(
        title: title,
        actions: actions,
        centerTitle: centerTitle,
        titleSpacing: titleSpacing,
        toolbarHeight: toolbarHeight,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final wide = ResponsiveLayout.isWide(maxWidth);
        final gutter = wide ? ResponsiveLayout.wideGutter : AppStyles.itemGap;
        final contentWidth = math.max(
          0.0,
          math.min(maxWidth - 2 * gutter, ResponsiveLayout.readingWidth),
        );
        final sideInset = math.max(0.0, (maxWidth - contentWidth) / 2);

        return AppBar(
          automaticallyImplyLeading: false,
          leadingWidth: sideInset + kToolbarHeight,
          leading: Padding(
            padding: EdgeInsetsDirectional.only(start: sideInset),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: showBackButton
                  ? BackButton(onPressed: onClose)
                  : CloseButton(
                      onPressed: () {
                        if (onClose != null) {
                          onClose!();
                        } else if (context.canPop()) {
                          context.pop();
                        } else {
                          ListSelection.clear(context);
                        }
                      },
                    ),
            ),
          ),
          title: title,
          centerTitle: centerTitle,
          titleSpacing: titleSpacing,
          toolbarHeight: toolbarHeight,
          actions: [
            ...?actions,
            if (sideInset > 0) SizedBox(width: sideInset),
          ],
        );
      },
    );
  }
}
