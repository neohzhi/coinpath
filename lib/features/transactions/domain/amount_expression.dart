import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/core/utils/money_entry.dart';
import 'package:coinpath/features/transactions/domain/calc_expression_evaluator.dart';
import 'package:coinpath/l10n/app_localizations.dart';

enum CalcOp { add, subtract, multiply, divide }

extension CalcOpX on CalcOp {
  /// Shown to the user.
  String get symbol => switch (this) {
    CalcOp.add => '+',
    CalcOp.subtract => '\u2212',
    CalcOp.multiply => '\u00D7',
    CalcOp.divide => '\u00F7',
  };

  /// Understood by [CalcExpressionEvaluator].
  String get operator => switch (this) {
    CalcOp.add => '+',
    CalcOp.subtract => '-',
    CalcOp.multiply => '*',
    CalcOp.divide => '/',
  };

  /// For screen readers (default English fallback).
  String get spoken => switch (this) {
    CalcOp.add => 'plus',
    CalcOp.subtract => 'minus',
    CalcOp.multiply => 'times',
    CalcOp.divide => 'divided by',
  };

  /// Localized operator name for screen readers.
  String localizedSpoken(AppLocalizations l10n) => switch (this) {
    CalcOp.add => l10n.calcOpPlus,
    CalcOp.subtract => l10n.calcOpMinus,
    CalcOp.multiply => l10n.calcOpTimes,
    CalcOp.divide => l10n.calcOpDividedBy,
  };
}

/// One finished number and the operator that follows it ("12.50 +").
class ExprTerm {
  const ExprTerm(this.value, this.op);
  final double value;
  final CalcOp op;
}

/// The finished part of a calculation typed with the wallet-style field:
/// `12.50 + 3.00 ×` and the number still being typed is "the current" value.
///
/// Immutable; every change returns a new expression. Evaluation goes through
/// the strict [CalcExpressionEvaluator], so operator precedence is the usual
/// one (2 + 3 × 4 = 14) and division by zero is reported as invalid.
class AmountExpression {
  const AmountExpression([this.terms = const []]);

  final List<ExprTerm> terms;

  bool get isEmpty => terms.isEmpty;
  bool get isNotEmpty => terms.isNotEmpty;
  ExprTerm? get last => terms.isEmpty ? null : terms.last;

  AmountExpression push(double value, CalcOp op) =>
      AmountExpression([...terms, ExprTerm(value, op)]);

  /// Tapping a different operator right after one replaces it instead of adding a 0.
  AmountExpression replaceLastOperator(CalcOp op) {
    if (terms.isEmpty) return this;
    return AmountExpression([
      ...terms.sublist(0, terms.length - 1),
      ExprTerm(terms.last.value, op),
    ]);
  }

  AmountExpression get withoutLast => terms.isEmpty
      ? this
      : AmountExpression(terms.sublist(0, terms.length - 1));

  /// The result with [current] as the number being typed, rounded to [decimals].
  /// `null` when invalid (e.g. division by zero, non-finite, or overflow).
  double? evaluate(double current, {int decimals = 2}) {
    if (terms.isEmpty) return Money.roundTo(current, decimals);
    final places = decimals < 2 ? 2 : decimals;
    final text = StringBuffer();
    for (final t in terms) {
      text
        ..write(t.value.toStringAsFixed(places))
        ..write(t.op.operator);
    }
    text.write(current.toStringAsFixed(places));
    final v = CalcExpressionEvaluator.evaluate(text.toString());
    if (v == null || !v.isFinite) return null;
    final scaled = v.abs() * MoneyEntry.scale(decimals);
    if (!scaled.isFinite || scaled.round() > MoneyEntry.maxMinor) return null;
    return Money.roundTo(v, decimals);
  }

  /// "12.50 + 3.00 ×" using [format] for the numbers.
  String describe(String Function(double value) format) =>
      terms.map((t) => '${format(t.value)} ${t.op.symbol}').join(' ');

  /// For screen readers: "12.50 plus 3.00 times".
  String describeSpoken(
    String Function(double value) format, {
    String Function(CalcOp op)? opSpoken,
  }) => terms
      .map((t) => '${format(t.value)} ${opSpoken?.call(t.op) ?? t.op.spoken}')
      .join(' ');
}
