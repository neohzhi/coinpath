import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/utils/money_entry.dart';
import 'package:coinpath/l10n/locale_config.dart';

class CurrencyText extends ConsumerWidget {
  final double amount;
  final TextStyle? style;
  final bool showSign;
  final bool isExpense;
  final bool isIncome;
  final bool hideInPrivacy;

  const CurrencyText({
    super.key,
    required this.amount,
    this.style,
    this.showSign = false,
    this.isExpense = false,
    this.isIncome = false,
    this.hideInPrivacy = true,
  });

  static TextStyle _withTabularFigures(TextStyle? base) {
    final resolved = base ?? const TextStyle();
    final existing = resolved.fontFeatures;
    if (existing == null || existing.isEmpty) {
      return resolved.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
    }
    final hasTabular = existing.any((f) => f.feature == 'tnum' && f.value == 1);
    if (hasTabular) return resolved;
    return resolved.copyWith(
      fontFeatures: [...existing, const FontFeature.tabularFigures()],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyProvider);
    final effectiveStyle = _withTabularFigures(style);
    if (hideInPrivacy && money.hidden) {
      return Text(
        MoneyFormat.mask,
        semanticsLabel: context.l10n.amountHidden,
        style: effectiveStyle.copyWith(letterSpacing: 2),
      );
    }

    if (!showSign) {
      return Text(
        money.format(amount, hideInPrivacy: false),
        style: effectiveStyle,
      );
    }

    final scaled = amount.abs() * MoneyEntry.scale(money.decimals);
    final isZero = !scaled.isFinite || scaled.round() == 0;
    String sign = '';
    if (!isZero) {
      if (isExpense) {
        sign = '-';
      } else if (isIncome) {
        sign = '+';
      } else if (amount < 0) {
        sign = '-';
      } else if (amount > 0) {
        sign = '+';
      }
    }

    final formatted = money.format(amount.abs(), hideInPrivacy: false);
    return Text('$sign$formatted', style: effectiveStyle);
  }
}
