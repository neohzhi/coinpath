import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/saved_order.dart';

List<String> ordered(List<String> items, String? saved) =>
    SavedOrder.apply<String>(items, saved, (s) => s);

void main() {
  group('SavedOrder', () {
    test('arranges items by the saved ids', () {
      final saved = SavedOrder.encode(['c', 'a', 'b']);
      expect(ordered(['a', 'b', 'c'], saved), ['c', 'a', 'b']);
    });

    test(
      'items missing from the saved order go last, in their original order',
      () {
        final saved = SavedOrder.encode(['b', 'a']);
        expect(ordered(['a', 'x', 'b', 'y'], saved), ['b', 'a', 'x', 'y']);
      },
    );

    test('ids that no longer exist are ignored', () {
      final saved = SavedOrder.encode(['gone', 'b', 'a']);
      expect(ordered(['a', 'b'], saved), ['b', 'a']);
    });

    test('no saved order, or an unreadable one, leaves the list unchanged', () {
      expect(ordered(['a', 'b'], null), ['a', 'b']);
      expect(ordered(['a', 'b'], 'not json'), ['a', 'b']);
      expect(ordered(['a', 'b'], '{"a": 1}'), ['a', 'b']);
    });

    test('ignores entries that are not ids', () {
      expect(ordered(['a', 'b'], '[1, null, "b", "a"]'), ['b', 'a']);
    });
  });
}
