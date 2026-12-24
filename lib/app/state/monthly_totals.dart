import 'package:coinpath/core/utils/money.dart';

class MonthlyTotals {
  const MonthlyTotals(this.month, this.income, this.expense);
  final DateTime month;
  final double income;
  final double expense;

  MonthlyTotals add({double income = 0, double expense = 0}) => MonthlyTotals(
    month,
    Money.round2(this.income + income),
    Money.round2(this.expense + expense),
  );
}
