import 'package:drift/drift.dart';

// Every table declares @DataClassName so Drift's generated row classes
// (AccountRow, ...) never collide with the domain models (Account, ...).
//
// Money is stored as integer minor units (cents): SUM / + are exact in SQL.

@DataClassName('AccountRow')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // AccountType.name
  IntColumn get balanceMinor => integer().withDefault(const Constant(0))();
  IntColumn get colorValue => integer()();
  IntColumn get iconCode => integer()();
  BoolColumn get isExcludedFromTotal =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get iconCode => integer()();
  IntColumn get colorValue => integer()();
  BoolColumn get isIncome => boolean().withDefault(const Constant(false))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionRow')
@TableIndex(name: 'idx_transactions_date', columns: {#date})
@TableIndex(name: 'idx_transactions_account_date', columns: {#accountId, #date})
@TableIndex(
  name: 'idx_transactions_category_date',
  columns: {#categoryId, #date},
)
@TableIndex(name: 'idx_transactions_to_account', columns: {#toAccountId})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get type => text()(); // TransactionType.name
  TextColumn get accountId => text().references(Accounts, #id)();
  TextColumn get toAccountId => text().nullable().references(Accounts, #id)();
  TextColumn get categoryId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get person => text().nullable()();
  TextColumn get place => text().nullable()();
  BoolColumn get hasAttachment =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isRecurring => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetRow')
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get limitMinor => integer()();
  TextColumn get categoryIdsJson => text().withDefault(const Constant('[]'))();
  TextColumn get period => text()(); // BudgetPeriod.name
  BoolColumn get rolloverEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get rolloverMinor => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One JSON document per row for small, rarely-edited collections.
mixin DocColumns on Table {
  TextColumn get id => text()();
  TextColumn get data => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GoalRow')
class Goals extends Table with DocColumns {}

@DataClassName('SubscriptionRow')
class Subscriptions extends Table with DocColumns {}

@DataClassName('LoanRow')
class Loans extends Table with DocColumns {}

@DataClassName('BillSplitRow')
class BillSplits extends Table with DocColumns {}

@DataClassName('AssetRow')
class Assets extends Table with DocColumns {}

@DataClassName('TemplateRow')
class Templates extends Table with DocColumns {}

@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();

  @override
  Set<Column> get primaryKey => {settingKey};
}
