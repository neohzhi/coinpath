// Widget tests for the Home hero carousel. Run with: flutter test
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/widgets/app_logo.dart';

import '../../support/in_memory_ledger_repository.dart';

import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/home/presentation/home_view.dart';

class _Env {
  _Env(this.container);
  final ProviderContainer container;
  AppController get ctl => container.read(appControllerProvider.notifier);
}

Account _account(String id, String name, double balance) => Account(
  id: id,
  name: name,
  type: AccountType.savings,
  balance: balance,
  colorValue: 0xFF1E88E5,
  iconCode: Icons.savings.codePoint,
);

Future<_Env> _pump(
  WidgetTester tester, {
  List<Account> extra = const [],
  double textScale = 1.0,
}) async {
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
  final env = _Env(container);
  for (final a in extra) {
    await env.ctl.addAccount(a);
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const HomeView(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

Future<void> _swipeLeft(WidgetTester tester) async {
  await tester.drag(find.byType(PageView), const Offset(-320, 0));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'the app bar shows the Coinpath logo (with a safe fallback if the asset is missing)',
    (tester) async {
      await _pump(tester);
      expect(find.byType(AppLogo), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('one account: just the Total card, no carousel or dots', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Total balance'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.text('1 account'), findsOneWidget);
  });

  testWidgets('several accounts: Total first, then one card per account', (
    tester,
  ) async {
    await _pump(tester, extra: [_account('sav', 'Savings', 500)]);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('Total balance'), findsOneWidget);
    expect(find.bySemanticsLabel('Show All accounts'), findsOneWidget);
    expect(find.bySemanticsLabel('Show Savings'), findsOneWidget);
    expect(find.bySemanticsLabel('Show Cash'), findsOneWidget);
  });

  testWidgets('swiping left reveals the next account card', (tester) async {
    await _pump(tester, extra: [_account('sav', 'Savings', 500)]);
    await _swipeLeft(tester); // Total -> Cash
    expect(
      find.descendant(of: find.byType(PageView), matching: find.text('Cash')),
      findsWidgets,
    );
    await _swipeLeft(tester); // Cash -> Savings
    expect(
      find.descendant(
        of: find.byType(PageView),
        matching: find.text('Savings'),
      ),
      findsWidgets,
    );
  });

  testWidgets('the dots are real buttons: tapping one jumps to that card', (
    tester,
  ) async {
    await _pump(tester, extra: [_account('sav', 'Savings', 500)]);
    await tester.tap(find.bySemanticsLabel('Show Savings'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(PageView),
        matching: find.text('Savings'),
      ),
      findsWidgets,
    );
  });

  testWidgets(
    'an account card opens Activity already filtered to that account',
    (tester) async {
      await _pump(tester, extra: [_account('sav', 'Savings', 500)]);
      await tester.tap(find.bySemanticsLabel('Show Savings'));
      await tester.pumpAndSettle();
      await tester.tap(
        find
            .descendant(
              of: find.byType(PageView),
              matching: find.text('Savings'),
            )
            .first,
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(InputChip, 'Savings'), findsOneWidget);
    },
  );

  testWidgets(
    'deleting the account being shown lands on a valid card (no crash)',
    (tester) async {
      final env = await _pump(tester, extra: [_account('sav', 'Savings', 500)]);
      await tester.tap(find.bySemanticsLabel('Show Savings'));
      await tester.pumpAndSettle();
      expect(await env.ctl.deleteAccount('sav'), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text('Total balance'),
        findsOneWidget,
      ); // back to the single-account layout
    },
  );

  testWidgets('privacy mode hides the balance on every card', (tester) async {
    final env = await _pump(tester, extra: [_account('sav', 'Savings', 500)]);
    env.ctl.togglePrivacyMode();
    await tester.pumpAndSettle();
    expect(find.text('••••••'), findsWidgets);
    expect(find.textContaining('500'), findsNothing);
  });

  testWidgets('an excluded account says so', (tester) async {
    await _pump(
      tester,
      extra: [
        _account('sav', 'Savings', 500).copyWith(isExcludedFromTotal: true),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Show Savings'));
    await tester.pumpAndSettle();
    expect(find.text('Not in total'), findsOneWidget);
  });

  testWidgets('many accounts switch from dots to a counter with arrows', (
    tester,
  ) async {
    await _pump(
      tester,
      extra: [for (var i = 0; i < 7; i++) _account('a$i', 'Acct $i', i * 10.0)],
    );
    expect(find.text('1 / 9'), findsOneWidget);
    await tester.tap(find.byTooltip('Next card'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 9'), findsOneWidget);
  });

  testWidgets('no overflow at 2x text size, and tap targets are large enough', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _pump(
        tester,
        extra: [
          _account(
            'sav',
            'A savings account with a very long name',
            1234567.89,
          ),
        ],
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });

  testWidgets(
    'excluded account with long name has no overflow at 2x text scale',
    (tester) async {
      await _pump(
        tester,
        extra: [
          _account(
            'sav',
            'A savings account with a very long name',
            1234567.89,
          ).copyWith(isExcludedFromTotal: true),
        ],
        textScale: 2.0,
      );
      await tester.tap(
        find.bySemanticsLabel('Show A savings account with a very long name'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Not in total'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
