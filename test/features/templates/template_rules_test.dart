import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

const _accounts = [
  Account(
    id: 'a',
    name: 'Cash',
    type: AccountType.cash,
    balance: 0,
    colorValue: 1,
    iconCode: 2,
  ),
];
const _categories = [
  Category(id: 'food', name: 'Food', iconCode: 1, colorValue: 2),
  Category(
    id: 'pay',
    name: 'Salary',
    iconCode: 1,
    colorValue: 2,
    isIncome: true,
  ),
];

TransactionTemplate tmpl({
  String id = 't1',
  String name = 'Coffee',
  double amount = 4.5,
  TransactionType type = TransactionType.expense,
  String account = 'a',
  String category = 'food',
  int sortOrder = 0,
}) => TransactionTemplate(
  id: id,
  name: name,
  title: 'Latte',
  amount: amount,
  type: type,
  accountId: account,
  categoryId: category,
  sortOrder: sortOrder,
);

Map<TemplateField, String> check(
  TransactionTemplate t, [
  List<TransactionTemplate> existing = const [],
]) => validateTemplate(
  t,
  existing: existing,
  accounts: _accounts,
  categories: _categories,
);

void main() {
  group('validateTemplate', () {
    test('a good template has no errors', () => expect(check(tmpl()), isEmpty));

    test('name: required, trimmed, length-limited', () {
      expect(check(tmpl(name: '   ')).keys, [TemplateField.name]);
      expect(check(tmpl(name: 'x' * 41)).keys, [TemplateField.name]);
      expect(check(tmpl(name: 'x' * 40)), isEmpty);
    });

    test('name must be unique, ignoring case and spaces, but a template may keep its own name', () {
      final other = tmpl(id: 'other', name: 'Coffee');
      expect(check(tmpl(id: 'new', name: '  coffee '), [other]).keys, [
        TemplateField.name,
      ]);
      expect(check(tmpl(id: 'other', name: 'Coffee'), [other]), isEmpty);
    });

    test('amount: must be a positive, finite, sane number', () {
      expect(check(tmpl(amount: 0)).keys, [TemplateField.amount]);
      expect(check(tmpl(amount: -3)).keys, [TemplateField.amount]);
      expect(check(tmpl(amount: double.nan)).keys, [TemplateField.amount]);
      expect(check(tmpl(amount: double.infinity)).keys, [TemplateField.amount]);
      expect(check(tmpl(amount: 1e13)).keys, [TemplateField.amount]);
      expect(check(tmpl(amount: 0.01)), isEmpty);
    });

    test('transfers are not supported (a template cannot store a destination account)', () {
      expect(
        check(tmpl(type: TransactionType.transfer))
            .containsKey(TemplateField.type),
        isTrue,
      );
    });

    test(
      'account and category must exist, and the category must match the type',
      () {
        expect(check(tmpl(account: 'gone')).keys, [TemplateField.account]);
        expect(check(tmpl(category: 'gone')).keys, [TemplateField.category]);
        expect(check(tmpl(category: 'pay')).keys, [
          TemplateField.category,
        ]); // income category on an expense
        expect(
          check(tmpl(type: TransactionType.income, category: 'food')).keys,
          [TemplateField.category],
        );
        expect(
          check(tmpl(type: TransactionType.income, category: 'pay')),
          isEmpty,
        );
      },
    );

    test('several problems are all reported', () {
      final errors = check(tmpl(name: '', amount: 0, account: 'gone'));
      expect(errors.keys.toSet(), {
        TemplateField.name,
        TemplateField.amount,
        TemplateField.account,
      });
    });
  });

  group('templateIssues (post-save problems)', () {
    test('only reports account/category problems, not name or amount', () {
      final i = templateIssues(
        tmpl(name: '', amount: 0, account: 'gone', category: 'gone'),
        accounts: _accounts,
        categories: _categories,
      );
      expect(i.keys.toSet(), {TemplateField.account, TemplateField.category});
      expect(
        templateIssues(tmpl(), accounts: _accounts, categories: _categories),
        isEmpty,
      );
    });

    test('distinguishes empty IDs from deleted IDs', () {
      final emptyIssues = templateIssues(
        tmpl(account: '', category: ''),
        accounts: _accounts,
        categories: _categories,
      );
      expect(emptyIssues[TemplateField.account], 'Pick an account');
      expect(emptyIssues[TemplateField.category], 'Pick a category');

      final deletedIssues = templateIssues(
        tmpl(account: 'gone', category: 'gone'),
        accounts: _accounts,
        categories: _categories,
      );
      expect(deletedIssues[TemplateField.account], contains('was deleted'));
      expect(deletedIssues[TemplateField.category], contains('was deleted'));
    });
  });

  group('sortTemplates', () {
    test('orders by sortOrder', () {
      final s = sortTemplates([
        tmpl(id: 'c', sortOrder: 2),
        tmpl(id: 'a', sortOrder: 0),
        tmpl(id: 'b', sortOrder: 1),
      ]);
      expect(s.map((t) => t.id), ['a', 'b', 'c']);
    });
    test(
      'is stable: legacy templates (all sortOrder 0) keep their stored order',
      () {
        final s = sortTemplates([
          for (final id in ['z', 'y', 'x', 'w', 'v', 'u', 't', 's'])
            tmpl(id: id),
        ]);
        expect(s.map((t) => t.id), ['z', 'y', 'x', 'w', 'v', 'u', 't', 's']);
      },
    );
  });

  group('uniqueCopyName', () {
    test('adds "copy", then numbers', () {
      expect(uniqueCopyName('Coffee', []), 'Coffee copy');
      expect(
        uniqueCopyName('Coffee', [tmpl(name: 'Coffee copy')]),
        'Coffee copy 2',
      );
      expect(
        uniqueCopyName('Coffee', [
          tmpl(name: 'coffee copy'),
          tmpl(id: 'x', name: 'Coffee copy 2'),
        ]),
        'Coffee copy 3',
      );
    });
    test('never exceeds the length limit and keeps the suffix', () {
      final n = uniqueCopyName('y' * 40, []);
      expect(n.length <= kMaxTemplateNameLength, isTrue);
      expect(n.endsWith(' copy'), isTrue);
    });
    test(
      'duplicating a 40-char template multiple times produces unique names',
      () {
        final base = 'y' * 40;
        final copy1 = uniqueCopyName(base, []);
        final copy2 = uniqueCopyName(base, [tmpl(id: '1', name: copy1)]);
        final copy3 = uniqueCopyName(base, [
          tmpl(id: '1', name: copy1),
          tmpl(id: '2', name: copy2),
        ]);
        expect({copy1, copy2, copy3}, hasLength(3));
        for (final name in [copy1, copy2, copy3]) {
          expect(name.length <= kMaxTemplateNameLength, isTrue);
        }
      },
    );
  });

  group('model', () {
    test('JSON without sortOrder (older data) loads as 0', () {
      final t = TransactionTemplate.fromJson({
        'id': 'a',
        'name': 'n',
        'title': 't',
        'amount': 1,
        'type': 'expense',
        'accountId': 'a',
        'categoryId': 'c',
      });
      expect(t.sortOrder, 0);
      expect(t.notes, '');
    });
    test('JSON round trip keeps every field', () {
      final t = tmpl(sortOrder: 7).copyWith(notes: 'hi');
      final back = TransactionTemplate.fromJson(t.toJson());
      expect(back.sortOrder, 7);
      expect(back.notes, 'hi');
      expect(back.type, TransactionType.expense);
      expect(back.amount, 4.5);
    });
    test('copyWith changes only what it is given', () {
      final t = tmpl().copyWith(amount: 9);
      expect(t.amount, 9.0);
      expect(t.name, 'Coffee');
    });
  });
}
