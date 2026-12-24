import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/utils/money_entry.dart';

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyProvider);
    if (hideInPrivacy && money.hidden) {
      return Text(
        MoneyFormat.mask,
        semanticsLabel: 'Amount hidden', // not "bullet bullet bullet..."
        style: (style ?? const TextStyle()).copyWith(letterSpacing: 2),
      );
    }

    if (!showSign) {
      return Text(money.format(amount, hideInPrivacy: false), style: style);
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
    return Text('$sign$formatted', style: style);
  }
}
