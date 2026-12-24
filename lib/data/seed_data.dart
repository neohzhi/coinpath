import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';
import 'package:material_ui/material_ui.dart';

/// Build-time switch for showcase data:
///   flutter run --dart-define=COINPATH_DEMO=true
///
/// Previously every fresh install (and "Reset All Data") was filled with a fake
/// $4,850 checking account, $28,400 of stocks, Bitcoin, loans and goals, which
/// polluted real users' balances and net worth. Demo data is now opt-in.
const bool kSeedDemoData = bool.fromEnvironment(
  'COINPATH_DEMO',
  defaultValue: false,
);

class SeedData {
  SeedData._();

  /// Stable ids for the "catch-all" categories that deleted categories are
  /// merged into.
  static const String otherExpenseId = 'cat_other';
  static const String otherIncomeId = 'cat_other_income';

  static Category otherExpense() => Category(
    id: otherExpenseId,
    name: 'Other',
    iconCode: Icons.more_horiz.codePoint,
    colorValue: 0xFF546E7A,
    isDefault: true,
  );

  static Category otherIncome() => Category(
    id: otherIncomeId,
    name: 'Other Income',
    iconCode: Icons.more_horiz.codePoint,
    colorValue: 0xFF2E7D32,
    isIncome: true,
    isDefault: true,
  );

  // --------------------------------------------------------------- essentials

  static List<Account> accounts() {
    if (kSeedDemoData) return _demoAccounts();
    return [
      Account(
        id: 'acc_cash',
        name: 'Cash',
        type: AccountType.cash,
        balance: 0,
        colorValue: 0xFF43A047,
        iconCode: Icons.payments.codePoint,
      ),
    ];
  }

  static List<Category> categories() {
    return [
      _cat('cat_food', 'Food & Dining', Icons.restaurant, 0xFFFB8C00),
      _cat('cat_groceries', 'Groceries', Icons.shopping_cart, 0xFF43A047),
      _cat(
        'cat_transport',
        'Transport & Fuel',
        Icons.directions_car,
        0xFF039BE5,
      ),
      _cat('cat_shopping', 'Shopping', Icons.shopping_bag, 0xFF8E24AA),
      _cat('cat_entertainment', 'Entertainment', Icons.movie, 0xFFD81B60),
      _cat('cat_utilities', 'Bills & Utilities', Icons.lightbulb, 0xFFFDD835),
      _cat(
        'cat_health',
        'Health & Medical',
        Icons.medical_services,
        0xFFE53935,
      ),
      otherExpense(),
      _cat('cat_salary', 'Salary', Icons.work, 0xFF2E7D32, income: true),
      _cat(
        'cat_freelance',
        'Freelance & Side Hustle',
        Icons.laptop,
        0xFF00ACC1,
        income: true,
      ),
      _cat(
        'cat_investment',
        'Dividends & Interest',
        Icons.trending_up,
        0xFF3949AB,
        income: true,
      ),
      otherIncome(),
    ];
  }

  static Category _cat(
    String id,
    String name,
    IconData icon,
    int color, {
    bool income = false,
  }) => Category(
    id: id,
    name: name,
    iconCode: icon.codePoint,
    colorValue: color,
    isIncome: income,
    isDefault: true,
  );

  static List<TransactionItem> transactions() =>
      kSeedDemoData ? _demoTransactions() : [];
  static List<Budget> budgets() => kSeedDemoData ? _demoBudgets() : [];
  static List<SavingsGoal> goals() => kSeedDemoData ? _demoGoals() : [];
  static List<Subscription> subscriptions() =>
      kSeedDemoData ? _demoSubscriptions() : [];
  static List<LoanItem> loans() => kSeedDemoData ? _demoLoans() : [];
  static List<AssetItem> assets() => kSeedDemoData ? _demoAssets() : [];

  static List<TransactionTemplate> templates() {
    if (!kSeedDemoData) return [];
    return const [
      TransactionTemplate(
        id: 'tmpl_coffee',
        name: 'Morning Coffee',
        title: 'Coffee & Pastry',
        amount: 6.50,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        notes: 'Quick coffee run',
      ),
      TransactionTemplate(
        id: 'tmpl_groceries',
        name: 'Supermarket Run',
        title: 'Weekly Groceries',
        amount: 75.00,
        type: TransactionType.expense,
        accountId: 'acc_checking',
        categoryId: 'cat_groceries',
        notes: 'Fresh food replenishment',
      ),
    ];
  }

  // -------------------------------------------------------------------- demo

  static List<Account> _demoAccounts() => [
    Account(
      id: 'acc_checking',
      name: 'Checking Account',
      type: AccountType.bank,
      balance: 4850.00,
      colorValue: 0xFF00897B,
      iconCode: Icons.account_balance.codePoint,
    ),
    Account(
      id: 'acc_cash',
      name: 'Cash Wallet',
      type: AccountType.cash,
      balance: 320.00,
      colorValue: 0xFF43A047,
      iconCode: Icons.payments.codePoint,
    ),
    Account(
      id: 'acc_credit',
      name: 'Credit Card',
      type: AccountType.creditCard,
      balance: -640.50,
      colorValue: 0xFFE53935,
      iconCode: Icons.credit_card.codePoint,
    ),
    Account(
      id: 'acc_savings',
      name: 'High-Yield Savings',
      type: AccountType.savings,
      balance: 15200.00,
      colorValue: 0xFF1E88E5,
      iconCode: Icons.savings.codePoint,
    ),
  ];

  static List<TransactionItem> _demoTransactions() {
    final now = DateTime.now();
    return [
      TransactionItem(
        id: 'tx_1',
        title: 'Monthly Tech Salary',
        amount: 5200.00,
        type: TransactionType.income,
        accountId: 'acc_checking',
        categoryId: 'cat_salary',
        date: now.subtract(const Duration(days: 2)),
        notes: 'Direct deposit',
        tags: const ['Work'],
      ),
      TransactionItem(
        id: 'tx_2',
        title: "Trader Joe's Grocery Run",
        amount: 86.40,
        type: TransactionType.expense,
        accountId: 'acc_checking',
        categoryId: 'cat_groceries',
        date: now.subtract(const Duration(hours: 6)),
        tags: const ['Groceries'],
        place: "Trader Joe's",
      ),
      TransactionItem(
        id: 'tx_3',
        title: 'Blue Bottle Coffee',
        amount: 6.75,
        type: TransactionType.expense,
        accountId: 'acc_cash',
        categoryId: 'cat_food',
        date: now.subtract(const Duration(hours: 3)),
        tags: const ['Coffee'],
        person: 'Sarah',
        place: 'Blue Bottle Coffee',
      ),
      TransactionItem(
        id: 'tx_4',
        title: 'Shell Gas Station',
        amount: 45.00,
        type: TransactionType.expense,
        accountId: 'acc_credit',
        categoryId: 'cat_transport',
        date: now.subtract(const Duration(days: 1)),
        tags: const ['Car'],
        place: 'Shell Gas',
      ),
      TransactionItem(
        id: 'tx_5',
        title: 'Netflix Premium 4K',
        amount: 22.99,
        type: TransactionType.expense,
        accountId: 'acc_credit',
        categoryId: 'cat_entertainment',
        date: now.subtract(const Duration(days: 3)),
        tags: const ['Subscription'],
        isRecurring: true,
      ),
      TransactionItem(
        id: 'tx_6',
        title: 'Move to Emergency Fund',
        amount: 500.00,
        type: TransactionType.transfer,
        accountId: 'acc_checking',
        toAccountId: 'acc_savings',
        categoryId: 'cat_investment',
        date: now.subtract(const Duration(days: 1, hours: 2)),
      ),
    ];
  }

  static List<Budget> _demoBudgets() => [
    Budget(
      id: 'bgt_food',
      name: 'Dining & Groceries',
      limitAmount: 600,
      categoryIds: const ['cat_food', 'cat_groceries'],
      rolloverAmount: 42.50,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    Budget(
      id: 'bgt_entertainment',
      name: 'Fun & Entertainment',
      limitAmount: 250,
      categoryIds: const ['cat_entertainment', 'cat_shopping'],
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  static List<SavingsGoal> _demoGoals() => [
    SavingsGoal(
      id: 'goal_vacation',
      name: 'Japan Autumn Trip',
      targetAmount: 3500,
      currentAmount: 2150,
      targetDate: DateTime.now().add(const Duration(days: 120)),
      colorValue: 0xFFD81B60,
      iconCode: Icons.flight_takeoff.codePoint,
      notes: 'Flights and hotels',
      contributions: [
        GoalContribution(
          id: 'gc_1',
          amount: 1500,
          date: DateTime.now().subtract(const Duration(days: 30)),
          note: 'Initial deposit',
        ),
        GoalContribution(
          id: 'gc_2',
          amount: 650,
          date: DateTime.now().subtract(const Duration(days: 5)),
          note: 'Bonus',
        ),
      ],
    ),
  ];

  static List<Subscription> _demoSubscriptions() => const [
    Subscription(
      id: 'sub_netflix',
      name: 'Netflix 4K',
      amount: 22.99,
      cycle: BillingCycle.monthly,
      billingDay: 15,
      categoryId: 'cat_entertainment',
      accountId: 'acc_credit',
    ),
    Subscription(
      id: 'sub_spotify',
      name: 'Spotify Family',
      amount: 16.99,
      cycle: BillingCycle.monthly,
      billingDay: 28,
      categoryId: 'cat_entertainment',
      accountId: 'acc_credit',
    ),
  ];

  static List<LoanItem> _demoLoans() => [
    LoanItem(
      id: 'loan_alex',
      contactName: 'Alex Johnson',
      amount: 150,
      remainingAmount: 50,
      type: LoanType.lent,
      dueDate: DateTime.now().add(const Duration(days: 10)),
      note: 'Concert tickets split',
      payments: [
        LoanPayment(
          id: 'lp_1',
          amount: 100,
          date: DateTime.now().subtract(const Duration(days: 3)),
          notes: 'Venmo',
        ),
      ],
    ),
  ];

  static List<AssetItem> _demoAssets() => [
    AssetItem(
      id: 'asset_stocks',
      name: 'S&P 500 Index Fund',
      value: 28400,
      type: AssetType.stocks,
      iconCode: Icons.trending_up.codePoint,
      colorValue: 0xFF00897B,
      updatedAt: DateTime.now(),
    ),
    AssetItem(
      id: 'asset_btc',
      name: 'Bitcoin Holdings',
      value: 8250,
      type: AssetType.crypto,
      iconCode: Icons.currency_bitcoin.codePoint,
      colorValue: 0xFFFB8C00,
      updatedAt: DateTime.now(),
    ),
  ];
}
