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
      expect(l.moreTagsSub(1, 1), isNot(contains('•')));
      expect(l.accountsExcludedBadge, isNot(contains('•')));
      expect(l.assetsUpdatedMeta('Stocks', 'Jan 1'), isNot(contains('•')));
      expect(l.billsSummary('10', '5'), isNot(contains('•')));
      expect(
        l.captureSavedStillOff('Bank').toLowerCase(),
        isNot(contains('below')),
      );
      expect(l.subsPausedBadge, isNotEmpty);
      expect(l.loansContactHint, isNot(contains('John Doe')));
      expect(l.onboardingSlide3Point2, isNotEmpty);
      expect(l.txFormAllCategories(20), contains('20'));
    }
    expect(AppLocalizationsEn().moreTagsSub(1, 1), '1 tag, 1 person');
    expect(AppLocalizationsEn().moreTagsSub(2, 3), '2 tags, 3 people');
    expect(AppLocalizationsTa().navAnalytics, 'ஆய்வு');
    expect(
      AppLocalizationsEn().onboardingSlide3Point2.toLowerCase(),
      contains('optional notification access'),
    );
  });
}
