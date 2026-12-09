import 'package:pub_semver/pub_semver.dart';

enum PackageMaintenance { good, moderate, low, discontinued }

typedef StableReleaseSnapshot = ({
  String? version,
  DateTime checkedAt,
  DateTime? publishedAt,
  bool? discontinued,
});

final _publicationTimestamp = RegExp(
  r'^(\d{4})-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])'
  r'(?:T(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d(?:\.\d+)?'
  r'(?:Z|[+-](?:[01]\d|2[0-3]):?[0-5]\d))?$',
);

DateTime? parsePackagePublication(Object? value) {
  if (value is! String) return null;
  final match = _publicationTimestamp.firstMatch(value);
  if (match == null || match.end != value.length) return null;

  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final calendarDate = DateTime.utc(year, month, day);
  if (calendarDate.day != day) return null;

  return value.length == 10 ? calendarDate : DateTime.tryParse(value);
}

PackageMaintenance? classifyPackageMaintenance({
  required DateTime? publishedAt,
  required bool isDiscontinued,
  required DateTime now,
}) {
  if (isDiscontinued) return PackageMaintenance.discontinued;
  if (publishedAt == null || publishedAt.isAfter(now)) return null;

  return switch (now.difference(publishedAt).inDays) {
    <= 90 => PackageMaintenance.good,
    <= 365 => PackageMaintenance.moderate,
    _ => PackageMaintenance.low,
  };
}

PackageMaintenance? packageMaintenanceWarning({
  required DateTime? publishedAt,
  required bool? discontinued,
  required DateTime now,
}) {
  final status = classifyPackageMaintenance(
    publishedAt: publishedAt,
    isDiscontinued: discontinued == true,
    now: now,
  );
  return switch (status) {
    PackageMaintenance.low || PackageMaintenance.discontinued => status,
    _ => null,
  };
}

Version? parsePubVersion(String? value) {
  if (value == null || value.length > 256) return null;
  try {
    return Version.parse(value);
  } on FormatException {
    return null;
  }
}

bool isNewerPubVersion(String? candidate, String baseline) {
  final newer = parsePubVersion(candidate);
  final older = parsePubVersion(baseline);
  return newer != null && older != null && newer > older;
}
