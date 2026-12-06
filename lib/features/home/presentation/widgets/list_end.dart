import 'package:material_ui/material_ui.dart';

class ListEnd extends StatelessWidget {
  const ListEnd({super.key, required this.query});
  final String query;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Text(
          query.isNotEmpty
              ? "End of search results"
              : "You've reached the end!",
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
