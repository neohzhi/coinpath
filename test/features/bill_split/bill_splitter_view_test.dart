import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/bill_split/presentation/bill_splitter_view.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../../support/in_memory_ledger_repository.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets(
    'BillSplitterView parses CJK ideographic commas and marks localized self word paid',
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
}
