import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_filter.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/import_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../support/in_memory_ledger_repository.dart';

void main() {
  test('every CsvIssueCode localizes cleanly in all 5 locales', () {
    final samples = <CsvSkipIssue>[
      const CsvSkipIssue(CsvIssueCode.notTextCsv),
      const CsvSkipIssue(CsvIssueCode.unclosedQuote),
      const CsvSkipIssue(CsvIssueCode.tooManyRows, rowCount: 2, limit: 1),
      const CsvSkipIssue(
        CsvIssueCode.tooManyRows,
        rowCount: 20001,
        limit: 20000,
      ),
      const CsvSkipIssue(CsvIssueCode.tooManyRows, limit: 1),
      const CsvSkipIssue(CsvIssueCode.tooManyRows, limit: 20000),
      const CsvSkipIssue(CsvIssueCode.missingRequiredColumn, column: 'Date'),
      const CsvSkipIssue(CsvIssueCode.missingRequiredColumn, column: 'Amount'),
      const CsvSkipIssue(CsvIssueCode.noAccounts),
      const CsvSkipIssue(CsvIssueCode.extraValues, row: 3),
      const CsvSkipIssue(CsvIssueCode.textTooLongOrTooManyTags, row: 4),
      const CsvSkipIssue(CsvIssueCode.invalidAmount, row: 5),
      const CsvSkipIssue(CsvIssueCode.amountTooLarge, row: 6),
      const CsvSkipIssue(CsvIssueCode.invalidDate, row: 7, value: '31/02/2026'),
      const CsvSkipIssue(CsvIssueCode.invalidTransferDestination, row: 8),
    ];

    for (final locale in kSupportedLocales) {
      final l10n = lookupSafeAppLocalizations(locale);
      for (final issue in samples) {
        final text = localizedCsvIssue(issue, l10n);
        expect(text.trim(), isNotEmpty, reason: '$locale $issue');
        if (locale.languageCode != 'en' &&
            issue.code != CsvIssueCode.invalidDate &&
            issue.code != CsvIssueCode.missingRequiredColumn) {
          final enText = localizedCsvIssue(
            issue,
            lookupSafeAppLocalizations(const Locale('en')),
          );
          expect(text, isNot(enText), reason: '$locale $issue stayed English');
        }
      }
    }
  });

  test(
    'localizedTransactionTitle translates empty titles and keeps literal text',
    () {
      final untitled = TransactionItem(
        id: 't1',
        title: '',
        amount: 10,
        type: TransactionType.expense,
        accountId: 'a1',
        categoryId: 'c1',
        date: DateTime(2026, 5, 1),
      );
      final literal = untitled.copyWith(id: 't2', title: 'Imported item');

      final ms = lookupSafeAppLocalizations(const Locale('ms'));
      final zh = lookupSafeAppLocalizations(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      );

      expect(localizedTransactionTitle(untitled, ms), ms.csvImportedItem);
      expect(localizedTransactionTitle(untitled, zh), zh.csvImportedItem);
      expect(localizedTransactionTitle(literal, ms), 'Imported item');
      expect(localizedTransactionTitle(literal, zh), 'Imported item');
    },
  );

  test(
    'TransactionFilter matches untitled transactions by localized fallback',
    () {
      final untitled = TransactionItem(
        id: 't1',
        title: '',
        amount: 10,
        type: TransactionType.expense,
        accountId: 'a1',
        categoryId: 'c1',
        date: DateTime(2026, 5, 1),
      );
      const filter = TransactionFilter(query: 'diimport');
      expect(
        filter.matches(untitled, emptyTitleFallback: 'Item diimport'),
        isTrue,
      );
      expect(
        filter.matches(untitled, emptyTitleFallback: 'Imported item'),
        isFalse,
      );
    },
  );

  testWidgets(
    'TransactionTile localizes untitled row and AddEdit saves category edit without title',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      const acc = Account(
        id: 'a1',
        name: 'Cash',
        type: AccountType.cash,
        balance: 100,
        colorValue: 0xFF00796B,
        iconCode: 0,
      );
      const cat1 = Category(
        id: 'cat_food',
        name: 'Food & Dining',
        iconCode: 0,
        colorValue: 0xFFFF9800,
        isDefault: true,
      );
      const cat2 = Category(
        id: 'cat_shopping',
        name: 'Shopping',
        iconCode: 0,
        colorValue: 0xFF2196F3,
        isDefault: true,
      );
      final untitled = TransactionItem(
        id: 't1',
        title: '',
        amount: 12.5,
        type: TransactionType.expense,
        accountId: 'a1',
        categoryId: 'cat_food',
        date: DateTime(2026, 5, 1),
      );
      await repo.upsertAccount(acc);
      await repo.upsertCategory(cat1);
      await repo.upsertCategory(cat2);
      await repo.insertTransactions([untitled]);

      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(repo),
          initialAppDataProvider.overrideWithValue(
            AppData(
              accounts: [acc],
              categories: [cat1, cat2],
              transactions: [untitled],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      Widget wrap(Locale locale, Widget child) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: locale,
          supportedLocales: kSupportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(body: child),
        ),
      );

      await tester.pumpWidget(
        wrap(const Locale('ms'), TransactionTile(transaction: untitled)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Item diimport'), findsOneWidget);

      await tester.pumpWidget(
        wrap(
          const Locale('en'),
          AddEditTransactionView(transactionToEdit: untitled),
        ),
      );
      await tester.pumpAndSettle();

      // Change category and save without entering a title.
      await tester.tap(find.text('Shopping'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save Changes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      final updated = container.read(transactionsProvider).single;
      expect(updated.title, '');
      expect(updated.categoryId, 'cat_shopping');
    },
  );
}
