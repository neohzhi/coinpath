import 'package:material_ui/material_ui.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/core/utils/navigation.dart';

/// One transaction row. Previously this ~90-line widget tree was copy-pasted
/// in the home and transactions screens and had already drifted apart.
class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.compact = false,
  });

  final TransactionItem transaction;

  /// Compact = shorter date, no person/place chips (home screen).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsById = ref.watch(accountsByIdProvider);
    final categoriesById = ref.watch(categoriesByIdProvider);
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final tx = transaction;

    final category = categoriesById[tx.categoryId];
    final account = accountsById[tx.accountId];
    final toAccount = tx.toAccountId == null
        ? null
        : accountsById[tx.toAccountId!];

    final isExpense = tx.type == TransactionType.expense;
    final isIncome = tx.type == TransactionType.income;
    final badgeColor = isExpense
        ? context.expenseColor
        : (isIncome ? context.incomeColor : context.transferColor);
    final catColor = category != null
        ? Color(category.colorValue)
        : AppColors.primary;
    final muted = TextStyle(
      fontSize: 11,
      color: theme.textTheme.bodySmall?.color,
    );

    final accountLabel = tx.type == TransactionType.transfer
        ? '${account?.name ?? 'Account'} \u2192 ${toAccount?.name ?? 'Account'}'
        : (account?.name ?? 'Account');

    void open() =>
        context.pushPage<void>(AddEditTransactionView(transactionToEdit: tx));

    // Read as one sentence: "Lunch, expense, $12.50, Cash, March 3 2026, Food".
    final spoken = [
      tx.title,
      tx.type.displayName,
      money.hidden ? 'amount hidden' : money.format(tx.amount),
      accountLabel.replaceAll('\u2192', 'to'),
      DateText.longDate(tx.date),
      if (tx.type != TransactionType.transfer && category != null)
        category.name,
      if (tx.isRecurring) 'recurring',
    ].join(', ');

    return Semantics(
      button: true,
      label: spoken,
      hint: 'Opens the transaction for editing',
      excludeSemantics: true,
      onTap: open,
      child: AppCard(
        onTap: open,
        padding: const EdgeInsets.all(14),
        radius: 16,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: catColor.withAlpha(35),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                tx.type == TransactionType.transfer
                    ? Icons.swap_horiz
                    : AppIcons.resolve(category?.iconCode),
                color: tx.type == TransactionType.transfer
                    ? context.transferColor
                    : catColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tx.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (tx.hasAttachment) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.attach_file,
                          size: 14,
                          color: Colors.grey,
                        ),
                      ],
                      if (tx.isRecurring) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.repeat, size: 14, color: Colors.grey),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      Text(accountLabel, style: muted),
                      Text('\u2022', style: muted),
                      Text(
                        compact
                            ? DateText.shortDate(tx.date)
                            : DateText.date(tx.date),
                        style: muted,
                      ),
                      if (!compact && tx.person != null) ...[
                        Text('\u2022', style: muted),
                        Text(
                          '@${tx.person}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (!compact && tx.place != null) ...[
                        Text('\u2022', style: muted),
                        Text(tx.place!, style: muted),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: CurrencyText(
                    amount: tx.amount,
                    showSign: true,
                    isExpense: isExpense,
                    isIncome: isIncome,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
