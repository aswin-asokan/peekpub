import 'package:trelza_peekpub/shared/package_release.dart';

bool? favoriteHasUpdate(String savedVersion, String? latestVersion) {
  final latest = parsePubVersion(latestVersion);
  final saved = parsePubVersion(savedVersion);
  if (latest == null || saved == null) return null;
  return latest > saved;
}

final class SavedPackage {
  const SavedPackage({
    required this.name,
    required this.version,
    required this.savedAt,
  });

  final String name;
  final String version;
  final DateTime savedAt;

  static final _name = RegExp(r'^[a-z_][a-z0-9_]*$');

  static bool isValidName(String name) =>
      name.length <= 256 && _name.matchAsPrefix(name)?.end == name.length;
}
