import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/widgets/app_notice.dart';

void main() {
  Future<void> pumpTrigger(
    WidgetTester tester,
    void Function(ScaffoldMessengerState messenger) show,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => show(ScaffoldMessenger.of(context)),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('shows the message with the icon of its kind', (tester) async {
    await pumpTrigger(
      tester,
      (m) => showNotice(m, 'Saved it', kind: NoticeKind.success),
    );

    expect(find.text('Saved it'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  const icons = {
    NoticeKind.info: Icons.info_rounded,
    NoticeKind.warning: Icons.warning_amber_rounded,
    NoticeKind.error: Icons.error_rounded,
  };
  for (final MapEntry(key: kind, value: icon) in icons.entries) {
    testWidgets('a $kind notice has its own icon', (tester) async {
      await pumpTrigger(tester, (m) => showNotice(m, 'Message', kind: kind));

      expect(find.byIcon(icon), findsOneWidget);
    });
  }

  testWidgets('the action button runs its callback', (tester) async {
    var undone = false;
    await pumpTrigger(
      tester,
      (m) => showNotice(
        m,
        'Deleted',
        actionLabel: 'Undo',
        onAction: () => undone = true,
      ),
    );

    await tester.tap(find.text('Undo'));
    await tester.pump();

    expect(undone, isTrue);
  });

  test('the theme gives every notice the floating style', () {
    expect(
      AppTheme.lightTheme().snackBarTheme.behavior,
      SnackBarBehavior.floating,
    );
    expect(
      AppTheme.darkTheme().snackBarTheme.behavior,
      SnackBarBehavior.floating,
    );
  });
}
