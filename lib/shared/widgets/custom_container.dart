import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.spacing = 0,
    this.onTap,
  });
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedCard(
        onTap: onTap,
        padding: AppStyles.cardPadding,
        alignment: crossAxisAlignment,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
