import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/today.dart';

void main() {
  testWidgets('moves on at midnight while the app stays open', (tester) async {
    var now = DateTime(2026, 12, 31, 23, 59);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DayWatcher(child: SizedBox()),
      ),
    );
    expect(container.read(todayProvider), DateTime(2026, 12, 31));

    now = DateTime(2027);
    await tester.pump(const Duration(minutes: 1));
    expect(container.read(todayProvider), DateTime(2027));
  });
}
