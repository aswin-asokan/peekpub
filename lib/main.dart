import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/app/app.dart';
import 'package:trelza_peekpub/features/settings/data/shared_preferences_locale_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(PeekPubApp(locales: SharedPreferencesLocaleRepository(preferences)));
}
