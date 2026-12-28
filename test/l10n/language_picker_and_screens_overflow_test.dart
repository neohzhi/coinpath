import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/main_scaffold.dart';
import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/presentation/categories_view.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/legal/presentation/consent_checkbox.dart';
import 'package:coinpath/features/settings/presentation/language_settings_page.dart';
import 'package:coinpath/features/settings/presentation/settings_view.dart';
import 'package:coinpath/features/templates/presentation/template_editor_sheet.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';
import 'package:coinpath/l10n/locale_controller.dart';

import '../support/in_memory_ledger_repository.dart';

final RegExp _flagEmojiRegex = RegExp(r'[\u{1F1E6}-\u{1F1FF}]', unicode: true);

Future<ProviderContainer> _createPopulatedContainer({
  required Locale? initialOverride,
}) async {
  final repo = InMemoryLedgerRepository();
  final data = await AppBootstrap.load(repo, firstRunSeed: true);
  final container = ProviderContainer(
    overrides: [
      ledgerRepositoryProvider.overrideWithValue(repo),
      initialAppDataProvider.overrideWithValue(data),
      initialLocaleOverrideProvider.overrideWithValue(initialOverride),
      initialSystemLocalesProvider.overrideWithValue(const [
        Locale('en', 'MY'),
      ]),
    ],
  );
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
      title: 'Monthly Salary',
      amount: 5200.00,
      type: TransactionType.income,
      accountId: 'acc_cash',
      categoryId: 'cat_salary',
      date: DateTime.now(),
    ),
  ]);
  await container
      .read(appControllerProvider.notifier)
      .addBudget(
        Budget(
          id: '',
          name: 'Groceries & Dining Out',
          limitAmount: 1500,
          period: BudgetPeriod.monthly,
          categoryIds: const ['cat_groceries', 'cat_food'],
          rolloverEnabled: true,
          createdAt: DateTime.now(),
        ),
      );
  await container
      .read(appControllerProvider.notifier)
      .addGoal(
        SavingsGoal(
          id: '',
          name: 'Emergency Fund Reserve',
          targetAmount: 10000,
          currentAmount: 2500,
          targetDate: DateTime.now().add(const Duration(days: 120)),
          iconCode: 0xe263,
          colorValue: 0xFF0E9F6E,
        ),
      );
  return container;
}

Future<void> _pumpLocalized(
  WidgetTester tester,
  ProviderContainer container,
  Widget child,
) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: AppTheme.lightTheme(),
          locale: ref.watch(localeOverrideProvider),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: kSupportedLocales,
          localeListResolutionCallback: resolveAppLocaleList,
          builder: (context, home) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: home!,
          ),
          home: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('LanguageSettingsPage across all 5 locales at 1.5x (320x640)', () {
    for (final locale in kSupportedLocales) {
      testWidgets(
        '${locale.toLanguageTag()}: no overflow, no flags, live switch',
        (tester) async {
          final container = await _createPopulatedContainer(
            initialOverride: locale,
          );
          addTearDown(container.dispose);
          final originalCurrency = container
              .read(appControllerProvider)
              .currency;

          await _pumpLocalized(tester, container, const LanguageSettingsPage());
          expect(tester.takeException(), isNull);

          final l10n = lookupSafeAppLocalizations(locale);
          expect(find.text(l10n.languageSystemDefault), findsOneWidget);

          // Verify currency independence note is rendered before scrolling.
          final money = container.read(moneyProvider);
          expect(
            find.text(
              l10n.languageCurrencyIndependenceNote(money.code, money.symbol),
            ),
            findsOneWidget,
          );

          // Verify zero country flag emojis on the top of the screen.
          for (final t in tester.widgetList<Text>(find.byType(Text))) {
            expect(
              _flagEmojiRegex.hasMatch(t.data ?? ''),
              isFalse,
              reason: 'Found unexpected flag emoji in "${t.data}"',
            );
          }

          final scrollable = find.byType(Scrollable).first;
          for (final option in kLocaleOptions) {
            final badgeFinder = find.text(option.shortCode);
            await tester.scrollUntilVisible(
              badgeFinder,
              200,
              scrollable: scrollable,
            );
            expect(badgeFinder, findsOneWidget);
            expect(find.text(option.endonym), findsWidgets);
          }

          // Verify zero country flag emojis across the Languages card as well.
          for (final t in tester.widgetList<Text>(find.byType(Text))) {
            expect(
              _flagEmojiRegex.hasMatch(t.data ?? ''),
              isFalse,
              reason: 'Found unexpected flag emoji in "${t.data}"',
            );
          }

          // Switching language updates immediately without mutating currency.
          final targetOption = kLocaleOptions.firstWhere(
            (o) =>
                o.locale ==
                (locale == const Locale('ms')
                    ? const Locale('ta')
                    : const Locale('ms')),
          );
          final targetBadge = find.text(targetOption.shortCode);
          await tester.ensureVisible(targetBadge);
          await tester.pumpAndSettle();
          await tester.tap(targetBadge);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(container.read(resolvedLocaleProvider), targetOption.locale);
          expect(
            container.read(appControllerProvider).currency,
            originalCurrency,
          );
        },
      );
    }
  });

  group('Core screens across all 5 locales at 1.5x (320x640)', () {
    for (final locale in kSupportedLocales) {
      testWidgets(
        '${locale.toLanguageTag()}: MainScaffold tabs + SettingsView',
        (tester) async {
          final container = await _createPopulatedContainer(
            initialOverride: locale,
          );
          addTearDown(container.dispose);
          final l10n = lookupSafeAppLocalizations(locale);

          await _pumpLocalized(tester, container, const MainScaffold());
          expect(tester.takeException(), isNull);

          final tabLabels = [
            l10n.navHome,
            l10n.navActivity,
            l10n.navBudgets,
            l10n.navAnalytics,
            l10n.navMore,
          ];
          for (final label in tabLabels) {
            await tester.tap(find.text(label).last);
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'Overflow on tab "$label" for ${locale.toLanguageTag()}',
            );
          }

          await _pumpLocalized(tester, container, const SettingsView());
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow on SettingsView for ${locale.toLanguageTag()}',
          );

          await _pumpLocalized(tester, container, const CategoriesView());
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow on CategoriesView for ${locale.toLanguageTag()}',
          );

          await _pumpLocalized(
            tester,
            container,
            Scaffold(
              body: Column(
                children: [
                  ConsentCheckbox(
                    value: false,
                    onChanged: (_) {},
                    onOpenTerms: () {},
                    onOpenPrivacy: () {},
                  ),
                  const Expanded(child: TemplateEditorSheet()),
                ],
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          final saveBtn = find.text(l10n.templatesSaveButton);
          await tester.ensureVisible(saveBtn);
          await tester.pumpAndSettle();
          await tester.tap(saveBtn);
          await tester.pumpAndSettle();
          expect(find.text(l10n.templateErrNameEmpty), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
