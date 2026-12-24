// Flutter's built-in accessibility guidelines + large-text overflow checks.
// Run with: flutter test test/a11y
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/main_scaffold.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';

import '../support/in_memory_ledger_repository.dart';

import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/templates/presentation/templates_view.dart';

const _tabs = ['Home', 'Activity', 'Budgets', 'Analytics', 'More'];

Future<void> _pumpApp(
  WidgetTester tester, {
  required Brightness brightness,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = const Size(1080, 2340); // 360 x 780 dp phone
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repo = InMemoryLedgerRepository();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
    ],
  );
  addTearDown(container.dispose);

  // Realistic content: long titles and amounts are what break at large text sizes.
  await container.read(appControllerProvider.notifier).addTransactions([
    TransactionItem(
      id: '',
      title: 'Weekly groceries at the neighbourhood supermarket',
      amount: 1234.56,
      type: TransactionType.expense,
      accountId: 'acc_cash',
      categoryId: 'cat_groceries',
      date: DateTime.now(),
      person: 'Alex',
      place: 'Supermarket',
    ),
    TransactionItem(
      id: '',
      title: 'Salary',
      amount: 5200,
      type: TransactionType.income,
      accountId: 'acc_cash',
      categoryId: 'cat_salary',
      date: DateTime.now(),
    ),
  ]);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const MainScaffold(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    group('${brightness.name} theme', () {
      for (final tab in _tabs) {
        testWidgets('$tab: tap targets and labels', (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await _pumpApp(tester, brightness: brightness);
            await _openTab(tester, tab);
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          } finally {
            handle.dispose();
          }
        });

        testWidgets('$tab: text contrast', (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await _pumpApp(tester, brightness: brightness);
            await _openTab(tester, tab);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            handle.dispose();
          }
        });

        for (final scale in [1.3, 2.0]) {
          testWidgets('$tab: no overflow at ${scale}x text size', (
            tester,
          ) async {
            await _pumpApp(tester, brightness: brightness, textScale: scale);
            await _openTab(tester, tab);
            // A RenderFlex overflow is reported as a framework exception.
            expect(tester.takeException(), isNull);
          });
        }
      }
    });
  }

  testWidgets('a transaction is announced as one complete sentence', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _pumpApp(tester, brightness: Brightness.light);
      await _openTab(tester, 'Activity');
      expect(
        find.bySemanticsLabel(
          RegExp(r'Weekly groceries.*Expense.*\$1,234\.56.*Cash'),
        ),
        findsOneWidget,
      );
    } finally {
      handle.dispose();
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'Templates screen (${brightness.name}): tap targets, labels, contrast, 2x text',
      (tester) async {
        final handle = tester.ensureSemantics();
        try {
          tester.view.physicalSize = const Size(1080, 2340);
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          final repo = InMemoryLedgerRepository();
          final data = await AppBootstrap.load(repo, firstRunSeed: true);
          final container = ProviderContainer(
            overrides: [
              ledgerRepositoryProvider.overrideWithValue(repo),
              initialAppDataProvider.overrideWithValue(data),
            ],
          );
          addTearDown(container.dispose);
          final ctl = container.read(appControllerProvider.notifier);
          await ctl.saveTemplate(
            const TransactionTemplate(
              id: '',
              name: 'A very long template name that should wrap or ellipsize cleanly',
              title: '',
              amount: 1234.5,
              type: TransactionType.expense,
              accountId: 'acc_cash',
              categoryId: 'cat_food',
            ),
          );
          await ctl.addTemplate(
            const TransactionTemplate(
              id: 'broken',
              name: 'Broken',
              title: 'Broken',
              amount: 5,
              type: TransactionType.expense,
              accountId: 'gone',
              categoryId: 'cat_food',
            ),
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.lightTheme(),
                darkTheme: AppTheme.darkTheme(),
                themeMode: brightness == Brightness.dark
                    ? ThemeMode.dark
                    : ThemeMode.light,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2.0)),
                  child: child!,
                ),
                home: const TemplatesView(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull); // no overflow at 2x

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        } finally {
          handle.dispose();
        }
      },
    );
  }

  for (final size in [const Size(844, 390), const Size(800, 490)]) {
    testWidgets(
      'MainScaffold has no overflow at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final repo = InMemoryLedgerRepository();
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
              home: const MainScaffold(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('More').last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
