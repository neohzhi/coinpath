import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/features/templates/domain/template_rules.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/locale_config.dart';

void main() {
  test('uniqueCopyName localizes suffix and respects max length', () {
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
}
