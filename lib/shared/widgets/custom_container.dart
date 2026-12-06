import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.spacing = 0,
  });
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: AppStyles.cardPadding,
      decoration: AppStyles.cardDecoration(context.colorScheme.secondary),
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
