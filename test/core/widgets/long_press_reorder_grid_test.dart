import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/widgets/long_press_reorder_grid.dart';

void main() {
  late List<(int, int)> moves;
  late int taps;

  Future<void> pumpGrid(WidgetTester tester) async {
    moves = [];
    taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LongPressReorderGrid<String>(
            items: const ['A', 'B', 'C', 'D'],
            idOf: (item) => item,
            childAspectRatio: 2,
            onReorder: (oldIndex, newIndex) => moves.add((oldIndex, newIndex)),
            itemBuilder: (context, item) => InkWell(
              onTap: () => taps++,
              child: Center(child: Text(item)),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows every item and a quick tap still reaches the item', (
    tester,
  ) async {
    await pumpGrid(tester);

    for (final label in ['A', 'B', 'C', 'D']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('B'));
    await tester.pump();

    expect(taps, 1);
    expect(moves, isEmpty);
  });

  testWidgets(
    'pressing and holding, then dragging onto another item, reorders on release',
    (tester) async {
      await pumpGrid(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await gesture.moveTo(tester.getCenter(find.text('D')));
      await tester.pump();
      await gesture.moveBy(const Offset(2, 2));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(moves, [(0, 3)]);
    },
  );

  testWidgets('releasing a held item where it started changes nothing', (
    tester,
  ) async {
    await pumpGrid(tester);

    final gesture = await tester.startGesture(tester.getCenter(find.text('B')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(moves, isEmpty);
  });
}
