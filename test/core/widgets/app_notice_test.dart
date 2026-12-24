import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/core/widgets/app_notice.dart';

void main() {
  Future<void> show(WidgetTester tester, {required bool screenReader}) async {
    // Set on the platform: the messenger sits above MaterialApp.builder, so a
    // MediaQuery override there would never reach it.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(accessibleNavigation: screenReader);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final key = GlobalKey<ScaffoldMessengerState>();
    await tester.pumpWidget(
      MaterialApp(scaffoldMessengerKey: key, home: const Scaffold()),
    );
    showNotice(key.currentState!, 'Deleted', actionLabel: 'Undo');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  }

  testWidgets('a notice with an action dismisses itself', (tester) async {
    await show(tester, screenReader: false);
    expect(find.text('Deleted'), findsNothing);
  });

  testWidgets('it stays, with a close button, for screen readers', (
    tester,
  ) async {
    await show(tester, screenReader: true);
    expect(find.text('Deleted'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });
}
