import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_bootstrap.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/categories/presentation/categories_view.dart';

import '../../support/in_memory_ledger_repository.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'category tiles wrap long names across multiple lines without overflow at ${scale}x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        final repo = InMemoryLedgerRepository();
        await AppBootstrap.load(repo, firstRunSeed: true);
        const longName = 'Very Long Custom Household Supplies Category';
        await repo.upsertCategory(
          Category(
            id: 'cat_long',
            name: longName,
            iconCode: Icons.home.codePoint,
            colorValue: 0xFF00897B,
            isIncome: false,
          ),
        );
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
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: const CategoriesView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final healthText = tester.widget<Text>(find.text('Health & Medical'));
        expect(healthText.maxLines, greaterThan(1));

        await tester.dragUntilVisible(
          find.text(longName),
          find.byType(GridView),
          const Offset(0, -300),
        );
        final longText = tester.widget<Text>(find.text(longName));
        expect(longText.maxLines, greaterThan(1));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
