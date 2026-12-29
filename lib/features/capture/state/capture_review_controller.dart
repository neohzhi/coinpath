import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/features/capture/domain/capture_review.dart';
import 'package:coinpath/features/capture/domain/captured_expense.dart';
import 'package:coinpath/features/capture/state/capture_providers.dart';

/// Reverses one review action.
typedef ReviewUndo = Future<void> Function();

/// The category and account the user picked on a card, by capture id.
final reviewPicksProvider =
    NotifierProvider<ReviewPicks, Map<String, ReviewChoice>>(ReviewPicks.new);

class ReviewPicks extends Notifier<Map<String, ReviewChoice>> {
  @override
  Map<String, ReviewChoice> build() => const {};

  void pick(String captureId, {String? categoryId, String? accountId}) {
    final current = state[captureId];
    state = {
      ...state,
      captureId: (
        categoryId: categoryId ?? current?.categoryId,
        accountId: accountId ?? current?.accountId,
      ),
    };
  }
}

/// Captures whose new app the user chose not to switch on. Kept here so the
/// choice survives the card being scrolled out of view.
final declinedAppsProvider = NotifierProvider<DeclinedApps, Set<String>>(
  DeclinedApps.new,
);

class DeclinedApps extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void setAllowed(String captureId, bool allowed) =>
      state = allowed ? state.difference({captureId}) : {...state, captureId};
}

/// The review queue, rebuilt whenever the queue or the ledger changes.
final reviewItemsProvider = Provider<List<ReviewItem>>((ref) {
  final money = ref.watch(moneyProvider);
  return buildReviewItems(
    pending: ref.watch(captureProvider.select((s) => s.pending)),
    transactions: ref.watch(transactionsProvider),
    expenseCategoryIds: {
      for (final c in ref.watch(categoriesProvider))
        if (!c.isIncome) c.id,
    },
    accountIds: [for (final a in ref.watch(accountsProvider)) a.id],
    currencyCode: money.code,
    decimals: money.decimals,
    amountsHidden: money.hidden,
    picks: ref.watch(reviewPicksProvider),
  );
});

/// Runs review actions one at a time. The state is true while one is running.
final captureReviewProvider = NotifierProvider<CaptureReviewController, bool>(
  CaptureReviewController.new,
);

class CaptureReviewController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Records [items], and switches the first one's app on when [allowApp] is
  /// true.
  ///
  /// Returns null, leaving the queue untouched, if another action is running,
  /// an item is not ready or the database write failed.
  Future<ReviewUndo?> save(List<ReviewItem> items, {bool allowApp = false}) =>
      _exclusive(() async {
        final entries = [for (final i in items) ?i.toTransaction()];
        if (entries.isEmpty || entries.length != items.length) return null;
        final commands = ref.read(appControllerProvider.notifier);
        final capture = ref.read(captureProvider.notifier);
        final outcome = await commands.importTransactions(entries);
        if (!outcome.saved) return null;
        final first = items.first.expense;
        final token = await capture.resolve([
          for (final i in items) i.expense.id,
        ], allowAppId: allowApp && first.appId.isNotEmpty ? first.appId : null);
        return () async {
          // Queue first: an interruption then leaves a flagged duplicate
          // rather than a lost payment.
          await capture.restore(token);
          await commands.removeTransactions(outcome.ids);
        };
      });

  Future<ReviewUndo?> dismiss(CapturedExpense expense) => _exclusive(() async {
    final capture = ref.read(captureProvider.notifier);
    final token = await capture.resolve([expense.id]);
    return () => capture.restore(token);
  });

  Future<T?> _exclusive<T>(Future<T?> Function() action) async {
    if (state) return null;
    state = true;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
