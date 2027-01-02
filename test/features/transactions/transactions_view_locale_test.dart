import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../../support/in_memory_ledger_repository.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets(
    'TransactionsView invalidates account/category search cache on locale change',
    (tester) async {
      const cash = Account(
        id: 'acc_cash',
        name: 'Cash',
        type: AccountType.cash,
        balance: 50,
        colorValue: 0xFF00796B,
        iconCode: 0,
      );
      const food = Category(
        id: 'cat_food',
        name: 'Food & Dining',
        iconCode: 0,
        colorValue: 0xFFFF9800,
        isDefault: true,
      );
      final tx = TransactionItem(
        id: 't1',
        title: 'Lunch',
        amount: 12,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        date: DateTime(2026, 5, 1),
      );
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(
            InMemoryLedgerRepository(),
          ),
          initialAppDataProvider.overrideWithValue(
            AppData(accounts: [cash], categories: [food], transactions: [tx]),
          ),
        ],
      );
      addTearDown(container.dispose);

      Widget wrap(Locale locale) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: locale,
          supportedLocales: kSupportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const TransactionsView(),
        ),
      );

      await tester.pumpWidget(wrap(const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cash'), findsOneWidget);

      await tester.pumpWidget(wrap(const Locale('ms')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tunai'), findsOneWidget);

      // Searching by the newly localized account name must match.
      await tester.enterText(find.byType(TextField), 'Tunai');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Lunch'), findsOneWidget);
    },
  );
}
