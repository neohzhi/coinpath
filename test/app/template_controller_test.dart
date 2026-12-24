import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/ledger_math.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';

import '../support/in_memory_ledger_repository.dart';

import 'package:coinpath/data/seed_data.dart';
import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

class H {
  H(this.container, this.repo);
  final ProviderContainer container;
  final InMemoryLedgerRepository repo;
  AppController get ctl => container.read(appControllerProvider.notifier);
  AppData get data => container.read(appControllerProvider);
  List<String> get names => data.templates.map((t) => t.name).toList();

  /// What a fresh app launch would show: reload everything from the repository.
  Future<List<String>> namesAfterRestart() async =>
      (await AppBootstrap.load(repo)).templates.map((t) => t.name).toList();
}

Future<H> boot() async {
  final repo = InMemoryLedgerRepository();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  var n = 0;
  final c = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
      idGeneratorProvider.overrideWithValue(() => 'id${++n}'),
    ],
  );
  addTearDown(c.dispose);
  return H(c, repo);
}

TransactionTemplate draft(
  String name, {
  double amount = 5,
  String category = 'cat_food',
  TransactionType type = TransactionType.expense,
}) => TransactionTemplate(
  id: '',
  name: name,
  title: '',
  amount: amount,
  type: type,
  accountId: 'acc_cash',
  categoryId: category,
);

Future<H> bootWith(List<String> names) async {
  final h = await boot();
  for (final n in names) {
    expect(await h.ctl.saveTemplate(draft(n)), isNull);
  }
  return h;
}

void main() {
  group('saveTemplate', () {
    test(
      'creates a template, assigns id/order, trims, and persists it',
      () async {
        final h = await boot();
        expect(
          await h.ctl.saveTemplate(draft('  Coffee  ', amount: 4.567)),
          isNull,
        );
        final t = h.data.templates.single;
        expect(t.id, 'id1');
        expect(t.name, 'Coffee');
        expect(t.title, 'Coffee'); // empty payee falls back to the name
        expect(t.amount, 4.57);
        expect((await h.repo.loadData()).templates.single.name, 'Coffee');
      },
    );

    test(
      'invalid input is rejected with a message and changes nothing',
      () async {
        final h = await boot();
        expect(await h.ctl.saveTemplate(draft('')), isNotNull);
        expect(await h.ctl.saveTemplate(draft('X', amount: 0)), isNotNull);
        expect(
          await h.ctl.saveTemplate(draft('X', type: TransactionType.transfer)),
          isNotNull,
        );
        expect(
          await h.ctl.saveTemplate(draft('X', category: 'cat_salary')),
          isNotNull,
        ); // income category on expense
        expect(h.data.templates, isEmpty);
        expect((await h.repo.loadData()).templates, isEmpty);
      },
    );

    test('duplicate names are rejected; editing keeps the same name', () async {
      final h = await bootWith(['Coffee']);
      expect(
        await h.ctl.saveTemplate(draft(' coffee ')),
        contains('already have'),
      );
      final existing = h.data.templates.single;
      expect(await h.ctl.saveTemplate(existing.copyWith(amount: 6)), isNull);
      expect(h.data.templates.single.amount, 6.0);
      expect(h.data.templates.length, 1);
    });

    test('editing keeps the template in its position', () async {
      final h = await bootWith(['A', 'B', 'C']);
      final b = h.data.templates[1];
      await h.ctl.saveTemplate(b.copyWith(name: 'B renamed'));
      expect(h.names, ['A', 'B renamed', 'C']);
      expect(await h.namesAfterRestart(), ['A', 'B renamed', 'C']);
    });
  });

  group('ordering', () {
    test('new templates go to the end', () async {
      final h = await bootWith(['A', 'B', 'C']);
      expect(h.names, ['A', 'B', 'C']);
    });

    test(
      'reorder takes the final position (onReorderItem) and survives a restart',
      () async {
        final h = await bootWith(['A', 'B', 'C', 'D']);
        await h.ctl.reorderTemplates(0, 2); // A ends up third -> B C A D
        expect(h.names, ['B', 'C', 'A', 'D']);
        await h.ctl.reorderTemplates(3, 0); // D to the top
        expect(h.names, ['D', 'B', 'C', 'A']);
        await h.ctl.reorderTemplates(0, 3); // top item to the very end
        expect(h.names, ['B', 'C', 'A', 'D']);
        expect(await h.namesAfterRestart(), ['B', 'C', 'A', 'D']);
      },
    );

    test('moving down by one and up by one', () async {
      final h = await bootWith(['A', 'B', 'C']);
      await h.ctl.reorderTemplates(0, 1);
      expect(h.names, ['B', 'A', 'C']);
      await h.ctl.reorderTemplates(2, 1);
      expect(h.names, ['B', 'C', 'A']);
    });

    test('reorder edge cases are harmless', () async {
      final h = await bootWith(['A', 'B']);
      await h.ctl.reorderTemplates(5, 0); // no such item
      await h.ctl.reorderTemplates(-1, 0);
      await h.ctl.reorderTemplates(0, 0); // same slot
      await h.ctl.reorderTemplates(1, 99); // already last, clamped
      expect(h.names, ['A', 'B']);
      await h.ctl.reorderTemplates(0, 99); // clamped to the end
      expect(h.names, ['B', 'A']);
    });

    test(
      'legacy templates (all sortOrder 0) keep their stored order',
      () async {
        final h = await boot();
        for (final n in ['Z', 'Y', 'X']) {
          await h.ctl.addTemplate(
            TransactionTemplate(
              id: 'old_$n',
              name: n,
              title: n,
              amount: 1,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_food',
            ),
          );
        }
        expect(await h.namesAfterRestart(), ['Z', 'Y', 'X']);
      },
    );
  });

  group('duplicate / delete / undo', () {
    test(
      'duplicate sits right below the original with a unique name',
      () async {
        final h = await bootWith(['A', 'B', 'C']);
        expect(await h.ctl.duplicateTemplate(h.data.templates[0].id), isNull);
        expect(h.names, ['A', 'A copy', 'B', 'C']);
        expect(await h.ctl.duplicateTemplate(h.data.templates[0].id), isNull);
        expect(h.names, ['A', 'A copy 2', 'A copy', 'B', 'C']);
        expect(await h.namesAfterRestart(), [
          'A',
          'A copy 2',
          'A copy',
          'B',
          'C',
        ]);
        expect(await h.ctl.duplicateTemplate('nope'), isNotNull);
      },
    );

    test(
      'delete, then undo restores the template in its old position',
      () async {
        final h = await bootWith(['A', 'B', 'C']);
        final b = h.data.templates[1];
        await h.ctl.deleteTemplate(b.id);
        expect(h.names, ['A', 'C']);
        expect(await h.namesAfterRestart(), ['A', 'C']);
        await h.ctl.addTemplate(b); // what the Undo action calls
        expect(h.names, ['A', 'B', 'C']);
        expect(await h.namesAfterRestart(), ['A', 'B', 'C']);
      },
    );
  });

  group('logTemplate', () {
    test('creates a real transaction, updates the balance, leaves the template alone', () async {
      final h = await bootWith(['Coffee']);
      final t = h.data.templates.single;
      final r = await h.ctl.logTemplate(t.id);
      expect(r.ok, isTrue);
      expect(r.transaction!.amount, 5.0);
      expect(r.transaction!.categoryId, 'cat_food');
      expect(h.data.accounts.byId('acc_cash')!.balance, -5.0);
      expect(h.data.templates.length, 1);

      // The id it returns is what "Undo" deletes.
      await h.ctl.deleteTransaction(r.transaction!.id);
      expect(h.data.accounts.byId('acc_cash')!.balance, 0.0);
    });

    test(
      'a broken template is refused with an explanation and logs nothing',
      () async {
        final h = await boot();
        await h.ctl.addTemplate(
          const TransactionTemplate(
            id: 'broken',
            name: 'Old',
            title: 'Old',
            amount: 5,
            type: TransactionType.expense,
            accountId: 'deleted-account',
            categoryId: 'cat_food',
          ),
        );
        expect(
          templateIssues(
            h.data.templates.single,
            accounts: h.data.accounts,
            categories: h.data.categories,
          ).containsKey(TemplateField.account),
          isTrue,
        );
        final r = await h.ctl.logTemplate('broken');
        expect(r.ok, isFalse);
        expect(r.error, contains('needs attention'));
        expect(h.data.transactions, isEmpty);
      },
    );

    test('unknown template id', () async {
      final h = await boot();
      expect((await h.ctl.logTemplate('nope')).error, isNotNull);
    });

    test('an income template adds money', () async {
      final h = await boot();
      expect(
        await h.ctl.saveTemplate(
          draft(
            'Pay',
            amount: 100,
            category: 'cat_salary',
            type: TransactionType.income,
          ),
        ),
        isNull,
      );
      await h.ctl.logTemplate(h.data.templates.single.id);
      expect(h.data.accounts.byId('acc_cash')!.balance, 100.0);
    });
  });

  group('references', () {
    test(
      'deleting a category moves templates to "Other" and keeps their order',
      () async {
        final h = await bootWith(['A', 'B', 'C']);
        await h.ctl.deleteCategory('cat_food');
        expect(h.data.templates.map((t) => t.categoryId).toSet(), {
          SeedData.otherExpenseId,
        });
        expect(h.names, ['A', 'B', 'C']);
        expect((await h.ctl.logTemplate(h.data.templates.first.id)).ok, isTrue);
      },
    );
  });
}
