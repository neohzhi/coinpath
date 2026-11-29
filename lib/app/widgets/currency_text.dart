import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_controller.dart';
import 'package:coinpath/app/state/app_providers.dart';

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
    // Rebuild only when privacy mode / currency change, not on every data edit.
    ref.watch(
      appControllerProvider.select(
        (d) => (d.isPrivacyMode, d.currencySymbol, d.currency),
      ),
    );
    final AppController state = ref.readApp();
    if (hideInPrivacy && state.isPrivacyMode) {
      return Text(
        '••••••',
        semanticsLabel: 'Amount hidden', // not "bullet bullet bullet..."
        style: (style ?? const TextStyle()).copyWith(letterSpacing: 2),
      );
    }

    String sign = '';
    if (showSign) {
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

    final formatted = state.formatAmount(amount.abs(), hideInPrivacy: false);
    return Text('$sign$formatted', style: style);
  }
}
