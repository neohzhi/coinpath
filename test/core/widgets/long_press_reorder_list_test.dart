import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/widgets/long_press_reorder_list.dart';

void main() {
  late List<(int, int)> moves;
  late int taps;

  Future<void> pumpList(WidgetTester tester) async {
    moves = [];
    taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LongPressReorderList<String>(
            items: const ['A', 'B', 'C'],
            idOf: (item) => item,
            spacing: 8,
            onReorder: (oldIndex, newIndex) => moves.add((oldIndex, newIndex)),
            itemBuilder: (context, item) => SizedBox(
              height: 80,
              child: InkWell(
                onTap: () => taps++,
                child: Center(child: Text(item)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows every item and a quick tap still reaches the item', (
    tester,
  ) async {
    await pumpList(tester);

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);

    await tester.tap(find.text('A'));
    await tester.pump();

    expect(taps, 1);
    expect(moves, isEmpty);
  });

  testWidgets('pressing and holding, then dragging, moves the item', (
    tester,
  ) async {
    await pumpList(tester);

    final gesture = await tester.startGesture(tester.getCenter(find.text('A')));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 100));
    await tester.pump();
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(moves, hasLength(1));
    expect(moves.single.$1, 0);
    expect(moves.single.$2, greaterThan(0));
  });

  testWidgets('dragging without holding first does not reorder', (
    tester,
  ) async {
    await pumpList(tester);

    await tester.drag(find.text('A'), const Offset(0, 160));
    await tester.pumpAndSettle();

    expect(moves, isEmpty);
  });
}
