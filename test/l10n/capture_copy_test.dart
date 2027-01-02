import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/l10n/locale_config.dart';

void main() {
  test('Malay captureEditA11y uses Sunting', () {
    final ms = lookupSafeAppLocalizations(const Locale('ms'));
    expect(ms.captureEditA11y('Coffee'), 'Sunting Coffee');
  });
}
