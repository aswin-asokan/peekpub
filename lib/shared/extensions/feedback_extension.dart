import 'package:material_ui/material_ui.dart';

extension FeedbackExtension on BuildContext {
  void showMessage(String? message) {
    if (message == null) return;
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(content: Text(message)));
  }
}
