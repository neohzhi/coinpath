import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/l10n/app_localizations_en.dart';
import 'package:coinpath/l10n/app_localizations_ms.dart';
import 'package:coinpath/l10n/app_localizations_ta.dart';
import 'package:coinpath/l10n/app_localizations_zh.dart';

void main() {
  test('localized copy omits emoji, middle dots, placeholder names, and qualifies permissions', () {
    final locales = [
      AppLocalizationsEn(),
      AppLocalizationsMs(),
      AppLocalizationsTa(),
      AppLocalizationsZh(),
      AppLocalizationsZhHant(),
    ];
    for (final l in locales) {
      expect(l.goalsAddedFunds('10', 'Trip'), isNot(contains('🎉')));
      expect(l.carouselExcludedSuffix(2), isNot(contains('·')));
      expect(l.carouselExcludedSuffix(2), isNot(contains('•')));
      expect(l.loansContactHint, isNot(contains('John Doe')));
      expect(l.onboardingSlide3Point2, isNotEmpty);
      expect(l.txFormAllCategories(20), contains('20'));
    }
    expect(
      AppLocalizationsEn().onboardingSlide3Point2.toLowerCase(),
      contains('optional notification access'),
    );
  });
}
