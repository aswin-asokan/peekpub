import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class SearchNotFound extends StatelessWidget {
  const SearchNotFound({super.key, required this.query});
  final String query;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppStyles.feedbackInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedSearchAlert,
              color: context.mutedTextColor,
              size: AppStyles.feedbackIconSize,
            ),
            const SizedBox(height: AppStyles.itemGap),
            Text(
              'No packages found for "$query"',
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
