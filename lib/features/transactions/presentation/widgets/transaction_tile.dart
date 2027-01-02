import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/widgets/currency_text.dart';
import 'package:coinpath/core/theme/app_colors.dart';
import 'package:coinpath/core/theme/app_theme.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/core/utils/navigation.dart';
import 'package:coinpath/core/widgets/app_card.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/transactions/presentation/add_edit_transaction_view.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// One transaction row shared by Home and Activity screens.
class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.compact = false,
    this.inCard = true,
    this.showTimeOnly = false,
  });

  final TransactionItem transaction;

  /// Compact = shorter date, no person/place chips (home screen).
  final bool compact;

  /// Whether to wrap the row in its own [AppCard] surface.
  final bool inCard;

  /// Shows only the time of day visually (when grouped under a date header).
  /// Screen-reader labels always include the full date.
  final bool showTimeOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final accountsById = ref.watch(accountsByIdProvider);
    final categoriesById = ref.watch(categoriesByIdProvider);
    final money = ref.watch(moneyProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final stackAmount = textScale > 1.3;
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
        : theme.colorScheme.primary;
    final iconColor = tx.type == TransactionType.transfer
        ? context.transferColor
        : catColor;
    final secondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final muted = TextStyle(fontSize: 11, color: secondaryColor);

    final fromName = account == null
        ? l10n.txTileAccountFallback
        : localizedAccountName(account, l10n);
    final toName = toAccount == null
        ? l10n.txTileAccountFallback
        : localizedAccountName(toAccount, l10n);
    final accountLabel = tx.type == TransactionType.transfer
        ? '$fromName \u2192 $toName'
        : fromName;
    final categoryLabel = category == null
        ? null
        : localizedCategoryName(category, l10n);

    void open() =>
        context.pushPage<void>(AddEditTransactionView(transactionToEdit: tx));

    final displayTitle = localizedTransactionTitle(tx, l10n);
    final personText = tx.person?.trim();
    final placeText = tx.place?.trim();

    final spoken = [
      displayTitle,
      tx.type.localized(l10n),
      money.hidden ? l10n.amountHidden : money.format(tx.amount),
      accountLabel.replaceAll('\u2192', l10n.txTileTo),
      DateText.longDate(tx.date, locale: tag),
      if (tx.type != TransactionType.transfer && categoryLabel != null)
        categoryLabel,
      if (tx.hasAttachment) l10n.txTileHasReceipt,
      if (tx.isRecurring) l10n.txTileRecurring,
      if (!compact && personText != null && personText.isNotEmpty)
        l10n.txTilePersonA11y(personText),
      if (!compact && placeText != null && placeText.isNotEmpty)
        l10n.txTilePlaceA11y(placeText),
    ].join(', ');

    final dateLabel = showTimeOnly
        ? DateText.time(context, tx.date, locale: tag)
        : (compact
              ? DateText.shortDate(tx.date, locale: tag)
              : DateText.date(tx.date, locale: tag));

    final amountWidget = CurrencyText(
      amount: tx.amount,
      showSign: tx.type != TransactionType.transfer,
      isExpense: isExpense,
      isIncome: isIncome,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: badgeColor,
      ),
    );

    final rowContent = Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: iconColor.withAlpha(35),
          child: Icon(
            tx.type == TransactionType.transfer
                ? Icons.swap_horiz
                : AppIcons.resolve(category?.iconCode),
            color: AppColors.iconOnTint(iconColor, isDark: isDark),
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
                      displayTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: stackAmount ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (tx.hasAttachment) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.attach_file, size: 14, color: secondaryColor),
                  ],
                  if (tx.isRecurring) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.repeat, size: 14, color: secondaryColor),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 2,
                children: [
                  Text(
                    accountLabel,
                    style: muted.copyWith(fontWeight: FontWeight.w500),
                  ),
                  Text(dateLabel, style: muted),
                  if (!compact && personText != null && personText.isNotEmpty)
                    Text(
                      '@$personText',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (!compact &&
                      placeText != null &&
                      placeText.isNotEmpty &&
                      placeText.toLowerCase() != displayTitle.toLowerCase())
                    Text(placeText, style: muted),
                ],
              ),
              if (stackAmount) ...[const SizedBox(height: 6), amountWidget],
            ],
          ),
        ),
        if (!stackAmount) ...[
          const SizedBox(width: 12),
          Flexible(flex: 0, child: amountWidget),
        ],
      ],
    );

    return Semantics(
      button: true,
      label: spoken,
      hint: l10n.txTileOpenHint,
      excludeSemantics: true,
      onTap: open,
      child: inCard
          ? AppCard(
              onTap: open,
              padding: const EdgeInsets.all(14),
              radius: AppRadii.md,
              child: rowContent,
            )
          : InkWell(
              onTap: open,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: rowContent,
              ),
            ),
    );
  }
}
