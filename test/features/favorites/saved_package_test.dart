import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';

void main() {
  test('favorite filters distinguish current, newer, and unknown versions', () {
    expect(favoriteHasUpdate('1.0.0', null), isNull);
    expect(favoriteHasUpdate('invalid', '1.0.0'), isNull);
    expect(favoriteHasUpdate('1.0.0', 'bad'), isNull);
    expect(favoriteHasUpdate('1.0.0', '1.0.0'), isFalse);
    expect(favoriteHasUpdate('2.0.0', '1.0.0'), isFalse);
    expect(favoriteHasUpdate('1.0.0', '2.0.0'), isTrue);
  });
}
