import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/font_styles.dart';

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
            const HugeIcon(
              icon: HugeIcons.strokeRoundedSearchAlert,
              color: AppStyles.mutedFeedbackColor,
              size: AppStyles.feedbackIconSize,
            ),
            const SizedBox(height: AppStyles.itemGap),
            Text(
              'No packages found for "$query"',
              textAlign: TextAlign.center,
              style: FontStyles.emptySearchText,
            ),
          ],
        ),
      ),
    );
  }
}
