import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/utils/paging.dart';

void main() {
  group('clampPage', () {
    test('keeps a valid page, clamps a stale one', () {
      expect(clampPage(2, 5), 2);
      expect(
        clampPage(7, 5),
        4,
      ); // an account was deleted while on the last page
      expect(clampPage(-1, 5), 0);
      expect(clampPage(3, 0), 0);
      expect(clampPage(0, 1), 0);
    });
  });
}
