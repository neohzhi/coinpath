import 'package:material_ui/material_ui.dart';

import 'package:coinpath/features/accounts/domain/account.dart';

/// Default icon for each account type (lives in the accounts feature so that
/// `core/` never depends on a feature).
extension AccountTypeIcon on AccountType {
  IconData get icon {
    switch (this) {
      case AccountType.bank:
        return Icons.account_balance;
      case AccountType.cash:
        return Icons.payments;
      case AccountType.creditCard:
        return Icons.credit_card;
      case AccountType.wallet:
        return Icons.account_balance_wallet;
      case AccountType.savings:
        return Icons.savings;
      case AccountType.investment:
        return Icons.trending_up;
    }
  }
}
