import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/font_styles.dart';

class ListEnd extends StatelessWidget {
  const ListEnd({super.key, required this.query});
  final String query;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppStyles.feedbackInset),
      child: Center(
        child: Text(
          query.isNotEmpty
              ? "End of search results"
              : "You've reached the end!",
          style: FontStyles.listEndText,
        ),
      ),
    );
  }
}
