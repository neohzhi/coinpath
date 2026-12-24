import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/home_widget/domain/widget_action.dart';
import 'package:coinpath/features/home_widget/state/widget_providers.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

void main() {
  group('WidgetAction.parse', () {
    test('add links carry the transaction type', () {
      final a = WidgetAction.parse(
        Uri.parse('coinpath://widget/add?type=income'),
      );
      expect((a as AddTransactionAction).type, TransactionType.income);
      final withFlag = WidgetAction.parse(
        Uri.parse('coinpath://widget/add?type=expense&homeWidget'),
      );
      expect((withFlag as AddTransactionAction).type, TransactionType.expense);
    });

    test('tabs and the templates picker', () {
      expect(
        WidgetAction.parse(Uri.parse('coinpath://widget/tab?i=2')),
        isA<OpenTabAction>(),
      );
      expect(
        WidgetAction.parse(Uri.parse('coinpath://widget/templates')),
        isA<OpenTemplatesAction>(),
      );
    });

    test('anything malformed or foreign is ignored', () {
      for (final bad in [
        'coinpath://widget/add?type=bogus',
        'coinpath://widget/tab?i=5',
        'coinpath://widget/template',
        'coinpath://widget/template?id=a%20b',
        'coinpath://other/add?type=income',
        'https://widget/add?type=income',
        'coinpath://widget/add/extra?type=income',
      ]) {
        expect(WidgetAction.parse(Uri.parse(bad)), isNull, reason: bad);
      }
      expect(WidgetAction.parse(null), isNull);
    });
  });

  group('pending widget action', () {
    test('a fresh action is taken exactly once', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(pendingWidgetActionProvider.notifier);
      final t0 = DateTime(2026, 11, 19, 10);
      n.post(const OpenTabAction(2), now: t0);
      final soon = t0.add(const Duration(seconds: 3));
      expect(n.take(now: soon), isA<OpenTabAction>());
      expect(n.take(now: soon), isNull);
    });

    test('a stale action is dropped, never run late', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(pendingWidgetActionProvider.notifier);
      final t0 = DateTime(2026, 11, 19, 10);
      n.post(const OpenTemplatesAction(), now: t0);
      expect(n.take(now: t0.add(const Duration(seconds: 11))), isNull);
      expect(c.read(pendingWidgetActionProvider), isNull);
    });
  });
}
