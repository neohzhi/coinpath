import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/money_format.dart';

void main() {
  test(
    'MoneyFormat handles foreign zero-decimal currency and standard mask',
    () {
      const jpy = MoneyFormat(code: 'JPY', symbol: 'JPY ', locale: 'en');
      expect(jpy.format(1234), 'JPY 1,234');
      const hidden = MoneyFormat(
        code: 'JPY',
        symbol: 'JPY ',
        hidden: true,
        locale: 'en',
      );
      expect(hidden.format(1234), MoneyFormat.mask);
    },
  );
}
