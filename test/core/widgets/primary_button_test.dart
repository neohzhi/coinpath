import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/widgets/primary_button.dart';

void main() {
  testWidgets('ignores taps while its action is still running', (tester) async {
    var calls = 0;
    final done = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(
            onPressed: () {
              calls++;
              return done.future;
            },
            child: const Text('Save'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    expect(calls, 1);

    done.complete();
    await tester.pump();
    await tester.tap(find.text('Save'));
    expect(calls, 2);
  });
}
