import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

void main() {
  test('publication dates are parsed as UTC', () {
    expect(parsePackagePublication('2024-02-29'), DateTime.utc(2024, 2, 29));
    expect(
      parsePackagePublication('2024-03-01T01:00:00.123456+02:00'),
      DateTime.utc(2024, 2, 29, 23, 0, 0, 123, 456),
    );
  });

  test('absent or malformed publication values are ignored', () {
    for (final value in [
      null,
      123,
      '',
      '2025-02-29',
      '2025-01-01T24:00:00Z',
      '2025-01-01T12:00:00',
    ]) {
      expect(parsePackagePublication(value), isNull, reason: '$value');
    }
  });

  test('maintenance bands use whole elapsed days', () {
    final now = DateTime.utc(2026, 12, 7, 12);
    final cases = {
      0: PackageMaintenance.good,
      90: PackageMaintenance.good,
      91: PackageMaintenance.moderate,
      365: PackageMaintenance.moderate,
      366: PackageMaintenance.low,
    };
    for (final entry in cases.entries) {
      expect(
        classifyPackageMaintenance(
          publishedAt: now.subtract(Duration(days: entry.key, hours: 23)),
          isDiscontinued: false,
          now: now,
        ),
        entry.value,
      );
    }
  });

  test('discontinued takes precedence and unavailable dates are unrated', () {
    final now = DateTime.utc(2026, 12, 7);
    final future = now.add(const Duration(seconds: 1));
    for (final publishedAt in [null, future]) {
      expect(
        classifyPackageMaintenance(
          publishedAt: publishedAt,
          isDiscontinued: false,
          now: now,
        ),
        isNull,
      );
    }
    for (final publishedAt in [null, future, now]) {
      expect(
        classifyPackageMaintenance(
          publishedAt: publishedAt,
          isDiscontinued: true,
          now: now,
        ),
        PackageMaintenance.discontinued,
      );
    }
  });
}
