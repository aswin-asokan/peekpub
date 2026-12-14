import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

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
          style: context.textTheme.bodySmall,
        ),
      ),
    );
  }
}
