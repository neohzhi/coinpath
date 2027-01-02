import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/widgets/empty_state.dart';
import 'package:coinpath/features/tags/presentation/tags_view.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

import '../../support/in_memory_ledger_repository.dart';

void main() {
  testWidgets(
    'TagsView removes raw pin emoji on Places tab and uses EmptyState when empty',
    (tester) async {
      final repo = InMemoryLedgerRepository();
      await AppBootstrap.load(repo, firstRunSeed: true);
      await repo.insertTransactions([
        TransactionItem(
          id: 'p1',
          title: 'Coffee',
          amount: 5.5,
          type: TransactionType.expense,
          accountId: 'acc_cash',
          categoryId: 'cat_food',
          date: DateTime.now(),
          place: 'Central Station',
        ),
      ]);
      final data = await AppBootstrap.load(repo);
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
            home: const TagsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);

      await tester.tap(find.text('Places (1)'));
      await tester.pumpAndSettle();

      expect(find.text('Central Station'), findsOneWidget);
      expect(find.textContaining('📍'), findsNothing);
      expect(find.text('1 transaction'), findsOneWidget);
    },
  );
}
