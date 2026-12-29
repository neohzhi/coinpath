import 'package:coinpath/features/capture/domain/captured_expense.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

/// Why a captured payment cannot be saved in one tap, most urgent first.
enum ReviewBlock {
  /// Privacy mode hides the amount, so it cannot be checked on the card.
  hiddenAmount,

  /// Another currency, or nothing left after rounding: the user types it.
  needsAmount,
  possibleDuplicate,
  missingCategory,
  missingAccount,
}

/// The category and account chosen for, or suggested for, one payment.
typedef ReviewChoice = ({String? categoryId, String? accountId});

/// A captured payment together with what saving it would record.
class ReviewItem {
  const ReviewItem({
    required this.expense,
    required this.amount,
    required this.choice,
    required this.possibleDuplicate,
    required this.block,
  });

  final CapturedExpense expense;

  /// In the ledger's currency; null when it cannot be used as is.
  final double? amount;
  final ReviewChoice choice;

  /// Kept apart from [block] so the warning shows even in privacy mode.
  final bool possibleDuplicate;
  final ReviewBlock? block;

  bool get canSave => block == null;

  /// A new app needs its own decision, so it is never saved in bulk.
  bool get canBulkSave => canSave && !expense.needsAppApproval;

  /// The ledger entry, or null while [block] is set. The id comes from the
  /// capture, so saving again after an interrupted save cannot add it twice.
  TransactionItem? toTransaction() {
    final value = amount;
    final category = choice.categoryId;
    final account = choice.accountId;
    if (!canSave || value == null || category == null || account == null) {
      return null;
    }
    return TransactionItem(
      id: 'cap_${expense.id}',
      title: expense.title,
      amount: value,
      type: TransactionType.expense,
      accountId: account,
      categoryId: category,
      date: expense.time,
    );
  }
}

/// A bank and a wallet often announce the same payment within minutes.
const _pairWindow = Duration(minutes: 10);

/// Builds the review queue, in the order of [pending].
///
/// [picks] are the user's own choices by capture id; they win over suggestions.
/// Ids that no longer exist are ignored, so a deleted category or account can
/// never be saved.
List<ReviewItem> buildReviewItems({
  required List<CapturedExpense> pending,
  required Iterable<TransactionItem> transactions,
  required Set<String> expenseCategoryIds,
  required List<String> accountIds,
  required String currencyCode,
  required int decimals,
  required bool amountsHidden,
  Map<String, ReviewChoice> picks = const {},
}) {
  final history = _latestByTitle(transactions);
  String? valid(String? id, Iterable<String> known) =>
      id != null && known.contains(id) ? id : null;

  ReviewItem build(CapturedExpense expense) {
    // Without a merchant the title is the app name, which says nothing about
    // what was bought.
    final past = expense.merchant == null ? null : history[_key(expense.title)];
    final pick = picks[expense.id];
    final ReviewChoice choice = (
      categoryId:
          valid(pick?.categoryId, expenseCategoryIds) ??
          valid(past?.categoryId, expenseCategoryIds),
      accountId:
          valid(pick?.accountId, accountIds) ??
          valid(past?.accountId, accountIds) ??
          (accountIds.length == 1 ? accountIds.single : null),
    );
    final rounded = expense.matchesCurrency(currencyCode)
        ? double.parse(expense.amount.toStringAsFixed(decimals))
        : null;
    final amount = rounded != null && rounded > 0 ? rounded : null;

    final possibleDuplicate =
        amount != null &&
        (expense.looksRecorded(transactions) ||
            pending.any((other) => _isPair(expense, other)));

    ReviewBlock? block() {
      if (amountsHidden) return ReviewBlock.hiddenAmount;
      if (amount == null) return ReviewBlock.needsAmount;
      if (possibleDuplicate) return ReviewBlock.possibleDuplicate;
      if (choice.categoryId == null) return ReviewBlock.missingCategory;
      if (choice.accountId == null) return ReviewBlock.missingAccount;
      return null;
    }

    return ReviewItem(
      expense: expense,
      amount: amount,
      choice: choice,
      possibleDuplicate: possibleDuplicate,
      block: block(),
    );
  }

  return [for (final expense in pending) build(expense)];
}

String _key(String title) => title.trim().toLowerCase();

Map<String, TransactionItem> _latestByTitle(
  Iterable<TransactionItem> transactions,
) {
  final latest = <String, TransactionItem>{};
  for (final t in transactions) {
    if (t.type != TransactionType.expense) continue;
    final key = _key(t.title);
    if (key.isEmpty) continue;
    final current = latest[key];
    if (current == null || t.date.isAfter(current.date)) latest[key] = t;
  }
  return latest;
}

bool _isPair(CapturedExpense a, CapturedExpense b) =>
    a.id != b.id &&
    a.appId != b.appId &&
    a.currency == b.currency &&
    (a.amount - b.amount).abs() < 0.005 &&
    a.time.difference(b.time).abs() <= _pairWindow;
