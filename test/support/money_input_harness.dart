import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import 'in_memory_ledger_repository.dart';

Future<void> pumpMoneyInput(
  WidgetTester tester,
  Widget child, {
  String? currency,
  String? currencySymbol,
}) async {
  final repo = InMemoryLedgerRepository();
  if (currency != null) {
    await repo.setSetting('currency', currency);
  }
  if (currencySymbol != null) {
    await repo.setSetting('currency_symbol', currencySymbol);
  }
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Presses one key: the keyboard appends it to what is shown.
Future<void> pressKey(
  WidgetTester tester,
  MoneyEditingController c,
  String key,
) async {
  await tester.enterText(find.byType(TextField).first, '${c.text}$key');
  await tester.pump();
}
