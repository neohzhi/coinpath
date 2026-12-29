import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/bill_split/presentation/bill_splitter_view.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/transactions_view.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../support/in_memory_ledger_repository.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  test('C13: uniqueCopyName localizes suffix and respects max length', () {
    const ms = Locale('ms');
    const zh = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
    final msL10n = lookupSafeAppLocalizations(ms);
    final zhL10n = lookupSafeAppLocalizations(zh);

    expect(uniqueCopyName('Kopi', const [], l10n: msL10n), 'Kopi salinan');
    expect(
      uniqueCopyName('Kopi', const [
        TransactionTemplate(
          id: '1',
          name: 'Kopi salinan',
          title: 'Kopi',
          amount: 5,
          type: TransactionType.expense,
          accountId: 'a1',
          categoryId: 'c1',
        ),
      ], l10n: msL10n),
      'Kopi salinan 2',
    );
    expect(uniqueCopyName('咖啡', const [], l10n: zhL10n), '咖啡 副本');
    expect(
      uniqueCopyName('a' * 40, const [], l10n: msL10n).length,
      lessThanOrEqualTo(kMaxTemplateNameLength),
    );
  });

  testWidgets(
    'C14: TransactionsView invalidates account/category search cache on locale change',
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

  testWidgets(
    'C15: BillSplitterView parses CJK ideographic commas and marks localized self word paid',
    (tester) async {
      const zhHans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(
            InMemoryLedgerRepository(),
          ),
          initialAppDataProvider.overrideWithValue(AppData()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: zhHans,
            supportedLocales: kSupportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: BillSplitterView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '晚餐');
      await tester.enterText(fields.at(1), '9000');
      await tester.enterText(fields.at(2), '小明、小红、我');
      await tester.pumpAndSettle();

      final saveBtn = find.byType(ElevatedButton).last;
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      final created = container.read(billSplitsProvider).single;
      expect(created.participants.map((p) => p.name), ['小明', '小红', '我']);
      expect(created.participants[0].hasPaid, isFalse);
      expect(created.participants[1].hasPaid, isFalse);
      expect(created.participants[2].hasPaid, isTrue);
    },
  );

  test('C17: Malay captureEditA11y uses Sunting', () {
    final ms = lookupSafeAppLocalizations(const Locale('ms'));
    expect(ms.captureEditA11y('Coffee'), 'Sunting Coffee');
  });

  test(
    'C18: MoneyFormat handles foreign zero-decimal currency and standard mask',
    () {
      final jpy = MoneyFormat(code: 'JPY', symbol: 'JPY ', locale: 'en');
      expect(jpy.format(1234), 'JPY 1,234');
      final hidden = MoneyFormat(
        code: 'JPY',
        symbol: 'JPY ',
        hidden: true,
        locale: 'en',
      );
      expect(hidden.format(1234), MoneyFormat.mask);
    },
  );
}
