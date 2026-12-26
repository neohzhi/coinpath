import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/utils/money_entry.dart';
import 'package:coinpath/features/transactions/domain/amount_expression.dart';

/// A [MoneyEditingController] that also keeps the finished part of a
/// calculation. The field shows the number being typed (wallet style); the
/// finished numbers and operators live in [expression].
///
///   type 12.50, tap +   ->  expression "12.50 +", field back to 0.00
///   type 3.00           ->  total = 15.50
///
/// Use [total] for the value to save.
class AmountExpressionController extends MoneyEditingController {
  AmountExpressionController({super.amount, super.decimals});

  AmountExpression _expression = const AmountExpression();

  AmountExpression get expression => _expression;
  bool get hasExpression => _expression.isNotEmpty;

  /// The result of the whole calculation including the number being typed;
  /// `null` when it is invalid (division by zero).
  double? get total => _expression.evaluate(amount ?? 0, decimals: decimals);

  /// Commits the number being typed and starts the next one.
  void pressOperator(CalcOp op) {
    final current = amount ?? 0;
    if (current == 0) {
      // Nothing typed since the last operator: just switch operator.
      if (hasExpression) {
        _expression = _expression.replaceLastOperator(op);
        notifyListeners();
      }
      return;
    }
    _expression = _expression.push(current, op);
    final before = value;
    applyAmount(0); // keep the expression
    if (value == before) notifyListeners();
  }

  /// Steps back one operation, putting its number back into the field.
  void undoOperation() {
    final last = _expression.last;
    if (last == null) return;
    _expression = _expression.withoutLast;
    final before = value;
    applyAmount(last.value);
    if (value == before) notifyListeners();
  }

  /// Collapses the calculation into its result. Returns false if it is invalid.
  bool equals() {
    final t = total;
    if (t == null || !t.isFinite) return false;
    if (!allowNegative && t < 0) return false;
    final scaled = t.abs() * MoneyEntry.scale(decimals);
    if (!scaled.isFinite || scaled.round() > MoneyEntry.maxMinor) return false;
    _expression = const AmountExpression();
    final before = value;
    applyAmount(t);
    if (value == before) notifyListeners();
    return true;
  }

  /// Back to 0.00 with no calculation.
  void reset() {
    _expression = const AmountExpression();
    final before = value;
    applyAmount(0);
    if (value == before) notifyListeners();
  }

  /// Setting an amount from outside (a template, editing) discards any calculation.
  @override
  void setAmount(double? value) {
    _expression = const AmountExpression();
    final before = this.value;
    applyAmount(value);
    if (this.value == before) notifyListeners();
  }
}
