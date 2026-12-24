import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/widgets/app_dropdown.dart';

void main() {
  const items = [
    AppDropdownItem(
      value: 'cash',
      label: 'Cash',
      icon: Icons.payments_outlined,
    ),
    AppDropdownItem(
      value: 'bank',
      label: 'Bank',
      icon: Icons.account_balance_outlined,
      detail: 'RM10.00',
    ),
    AppDropdownItem(value: 'card', label: 'Card'),
  ];

  Future<void> pumpDropdown(
    WidgetTester tester, {
    String? value,
    ValueChanged<String>? onChanged,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AppDropdown<String>(
              label: 'Account',
              value: value,
              items: items,
              onChanged: onChanged ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the selected choice in the field', (tester) async {
    await pumpDropdown(tester, value: 'cash');

    expect(find.text('Cash'), findsOneWidget);
    expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
  });

  testWidgets('opens a menu and reports the chosen value', (tester) async {
    String? picked;
    await pumpDropdown(tester, value: 'cash', onChanged: (v) => picked = v);

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();

    expect(find.text('Bank'), findsOneWidget);
    expect(
      find.text('RM10.00'),
      findsOneWidget,
    ); // secondary text is shown in the open menu

    await tester.tap(find.text('Bank'));
    await tester.pumpAndSettle();

    expect(picked, 'bank');
  });

  testWidgets('follows the parent when the selected value changes', (
    tester,
  ) async {
    await pumpDropdown(tester, value: 'cash');
    await pumpDropdown(tester, value: 'card');

    expect(find.text('Card'), findsOneWidget);
    expect(find.text('Cash'), findsNothing);
  });

  testWidgets('shows an error message under the field', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppDropdown<String>(
            items: items,
            onChanged: (_) {},
            label: 'Account',
            errorText: 'Pick an account',
          ),
        ),
      ),
    );

    expect(find.text('Pick an account'), findsOneWidget);
  });
}
