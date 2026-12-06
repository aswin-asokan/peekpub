import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';

class AppLayout extends StatelessWidget {
  const AppLayout({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveLayout.readingWidth,
    this.compactGutter = 0,
    this.childGutter = 0,
  });

  final Widget child;
  final double maxWidth;
  final double compactGutter;
  final double childGutter;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = ResponsiveLayout.isWide(constraints.maxWidth);
        final gutter = wide
            ? ResponsiveLayout.wideGutter - childGutter
            : compactGutter;
        final width = math.max(
          0.0,
          math.min(
            constraints.maxWidth - 2 * gutter,
            maxWidth + 2 * childGutter,
          ),
        );
        return Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: SizedBox(width: width, child: child),
        );
      },
    );
  }
}

class AppBrandingLayout extends StatelessWidget {
  const AppBrandingLayout({
    super.key,
    required this.text,
    required this.logo,
    this.spacing = 0,
  });

  final Widget text;
  final Widget logo;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < ResponsiveLayout.brandingRowWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppStyles.itemGap,
            children: [logo, text],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: spacing,
          children: [
            Flexible(child: text),
            logo,
          ],
        );
      },
    );
  }
}
