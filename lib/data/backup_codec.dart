import 'dart:convert';

import 'package:coinpath/data/import_rules.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/assets/domain/asset_item.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';
import 'package:coinpath/features/budgets/domain/budget.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/features/loans/domain/loan.dart';
import 'package:coinpath/features/subscriptions/domain/subscription.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/features/templates/domain/transaction_template.dart';

/// Everything that makes up a user's data set.
class BackupData {
  const BackupData({
    this.accounts = const [],
    this.categories = const [],
    this.transactions = const [],
    this.budgets = const [],
    this.goals = const [],
    this.subscriptions = const [],
    this.loans = const [],
    this.billSplits = const [],
    this.assets = const [],
    this.templates = const [],
    this.currency,
    this.currencySymbol,
  });

  final List<Account> accounts;
  final List<Category> categories;
  final List<TransactionItem> transactions;
  final List<Budget> budgets;
  final List<SavingsGoal> goals;
  final List<Subscription> subscriptions;
  final List<LoanItem> loans;
  final List<BillSplit> billSplits;
  final List<AssetItem> assets;
  final List<TransactionTemplate> templates;
  final String? currency;
  final String? currencySymbol;

  /// Number of records per collection, keyed like the JSON file.
  Map<String, int> get counts => {
    'accounts': accounts.length,
    'categories': categories.length,
    'transactions': transactions.length,
    'budgets': budgets.length,
    'goals': goals.length,
    'subscriptions': subscriptions.length,
    'loans': loans.length,
    'billSplits': billSplits.length,
    'assets': assets.length,
    'templates': templates.length,
  };

  /// This data, but with the collections named in [keys] taken from [other].
  /// Used when an older backup does not know about a collection (e.g. bill
  /// splits): the user's current records of that kind are kept, not erased.
  BackupData carryOver(BackupData other, Iterable<String> keys) {
    final k = keys.toSet();
    return BackupData(
      accounts: k.contains('accounts') ? other.accounts : accounts,
      categories: k.contains('categories') ? other.categories : categories,
      transactions: k.contains('transactions')
          ? other.transactions
          : transactions,
      budgets: k.contains('budgets') ? other.budgets : budgets,
      goals: k.contains('goals') ? other.goals : goals,
      subscriptions: k.contains('subscriptions')
          ? other.subscriptions
          : subscriptions,
      loans: k.contains('loans') ? other.loans : loans,
      billSplits: k.contains('billSplits') ? other.billSplits : billSplits,
      assets: k.contains('assets') ? other.assets : assets,
      templates: k.contains('templates') ? other.templates : templates,
      currency: currency,
      currencySymbol: currencySymbol,
    );
  }
}

class BackupParseResult {
  const BackupParseResult(
    this.data,
    this.warnings, {
    this.version = schemaVersionUnknown,
    this.exportedAt,
    this.carriedOver = const [],
  });

  static const int schemaVersionUnknown = 0;

  final BackupData data;

  /// Non-fatal observations (e.g. negative amounts, odd dates).
  final List<String> warnings;

  /// Format version of the file.
  final int version;

  /// When the file was exported, if it says so.
  final DateTime? exportedAt;

  /// Collections this (older) file does not contain at all. Restoring keeps the
  /// user's current records of these kinds instead of erasing them.
  final List<String> carriedOver;
}

/// Versioned, validated backup format.
///
/// * v1: `app`, `schemaVersion`, every collection (accounts…templates) and
///   per-collection completeness.
///
/// [decode] is all-or-nothing: it either returns a fully parsed [BackupData]
/// or throws [FormatException] (never any other exception type); nothing is
/// written until parsing succeeded, so a bad file can never leave the app
/// half-restored. It also refuses files that would silently erase data:
/// incomplete files, files without any account, files whose own record
/// counts do not match, duplicate ids, impossible values.
class BackupCodec {
  BackupCodec._();

  static const int schemaVersion = 1;
  static const String appId = 'coinpath';

  /// Sanity bounds (major currency units). Far above any real ledger, far below
  /// what could overflow the 64-bit integer sums the database uses.
  static const double maxAmount = 1e12;
  static const double maxBalance = 1e13;
  static const int maxNestingDepth = 16;
  static const int maxTotalRecords = 200000;

  static const _labels = {
    'accounts': 'accounts',
    'categories': 'categories',
    'transactions': 'transactions',
    'budgets': 'budgets',
    'goals': 'goals',
    'subscriptions': 'subscriptions',
    'loans': 'loans',
    'billSplits': 'bill splits',
    'assets': 'assets',
    'templates': 'templates',
  };

  /// Friendly name of a collection key, e.g. `billSplits` -> `bill splits`.
  static String labelOf(String key) => _labels[key] ?? key;

  static String encode(BackupData d, {DateTime? now, bool compact = false}) {
    final map = <String, dynamic>{
      'app': appId,
      'schemaVersion': schemaVersion,
      'exportedAt': (now ?? DateTime.now()).toIso8601String(),
      'currency': d.currency,
      'currencySymbol': d.currencySymbol,
      // Lets the importer detect a file that was cut off or edited.
      'counts': d.counts,
      'accounts': d.accounts.map((e) => e.toJson()).toList(),
      'categories': d.categories.map((e) => e.toJson()).toList(),
      'transactions': d.transactions.map((e) => e.toJson()).toList(),
      'budgets': d.budgets.map((e) => e.toJson()).toList(),
      'goals': d.goals.map((e) => e.toJson()).toList(),
      'subscriptions': d.subscriptions.map((e) => e.toJson()).toList(),
      'loans': d.loans.map((e) => e.toJson()).toList(),
      'billSplits': d.billSplits.map((e) => e.toJson()).toList(),
      'assets': d.assets.map((e) => e.toJson()).toList(),
      'templates': d.templates.map((e) => e.toJson()).toList(),
    };
    return compact
        ? jsonEncode(map)
        : const JsonEncoder.withIndent(' ').convert(map);
  }

  static const _collectionKeys = [
    'accounts',
    'categories',
    'transactions',
    'budgets',
    'goals',
    'subscriptions',
    'loans',
    'billSplits',
    'assets',
    'templates',
  ];

  static BackupParseResult decode(String text, {bool trusted = false}) {
    try {
      return _decode(text, trusted: trusted);
    } on FormatException {
      rethrow;
    } catch (_) {
      // A wrongly-typed value must read as "bad file", never as a crash.
      throw const FormatException(
        'This file contains unexpected or damaged values, so nothing was imported.',
      );
    }
  }

  static BackupParseResult _decode(String text, {bool trusted = false}) {
    final dynamic root;
    try {
      root = jsonDecode(text.startsWith('\uFEFF') ? text.substring(1) : text);
    } catch (_) {
      throw const FormatException('The file is not valid JSON.');
    }
    if (root is! Map) {
      throw const FormatException(
        'Unexpected file structure (expected a JSON object).',
      );
    }
    final map = Map<String, dynamic>.from(root);

    final app = map['app'];
    if (app != null && app != appId) {
      throw const FormatException('This backup was made by a different app.');
    }
    final rawVersion = map['schemaVersion'];
    if (rawVersion != null && (rawVersion is! int || rawVersion < 1)) {
      throw const FormatException('This file has an invalid version number.');
    }
    final version = (rawVersion as int?) ?? 1;
    if (version > schemaVersion) {
      throw FormatException(
        'This backup comes from a newer app version (schema $version). Update the app and try again.',
      );
    }
    if (!_collectionKeys.any(map.containsKey)) {
      throw const FormatException('No Coinpath data found in this file.');
    }

    // Completeness: a file always carries every collection. A missing one means
    // the file was cut off or edited; restoring it would silently erase that data.
    final missing = [
      for (final k in _collectionKeys)
        if (map[k] == null) k,
    ];
    if (missing.isNotEmpty) {
      throw FormatException(
        'This backup is incomplete (missing ${missing.map(labelOf).join(', ')}). '
        'It may have been cut off or edited, so nothing was imported.',
      );
    }

    var totalRecords = 0;
    List<T> list<T>(
      String key,
      T Function(Map<String, dynamic>) fromJson, {
      void Function(Map<String, dynamic>, {bool trusted})? check,
    }) {
      final raw = map[key];
      if (raw == null) return <T>[];
      if (raw is! List) {
        throw FormatException('"${labelOf(key)}" must be a list.');
      }
      totalRecords += raw.length;
      if (!trusted && totalRecords > maxTotalRecords) {
        throw const FormatException(
          'This backup contains too many records (over $maxTotalRecords); nothing was imported.',
        );
      }
      final out = <T>[];
      final seen = <String>{};
      for (var i = 0; i < raw.length; i++) {
        final Map<String, dynamic> m;
        try {
          m = Map<String, dynamic>.from(raw[i] as Map);
          _checkValues(m, '', trusted);
          check?.call(m, trusted: trusted);
          final id = m['id'];
          if (id is! String || id.isEmpty) {
            throw const FormatException('missing id');
          }
          if (!seen.add(id)) {
            throw FormatException(
              'Two ${labelOf(key)} share the same id ("$id"); nothing was imported.',
            );
          }
          out.add(fromJson(m));
        } on FormatException catch (e) {
          if (e.message.startsWith('Two ')) rethrow;
          throw FormatException(
            'Record #${i + 1} in "${labelOf(key)}" is not valid (${e.message}); nothing was imported.',
          );
        } catch (_) {
          throw FormatException(
            'Record #${i + 1} in "${labelOf(key)}" is damaged; nothing was imported.',
          );
        }
      }
      return out;
    }

    String? optionalString(String key, int maxLength) {
      final v = map[key];
      if (v == null) return null;
      if (v is! String || v.trim().isEmpty || v.length > maxLength) {
        throw FormatException('The $key in this backup is not valid.');
      }
      return v;
    }

    final data = BackupData(
      accounts: list('accounts', Account.fromJson, check: _checkAccount),
      categories: list('categories', Category.fromJson, check: _checkCategory),
      transactions: list(
        'transactions',
        TransactionItem.fromJson,
        check: _checkTransaction,
      ),
      budgets: list('budgets', Budget.fromJson, check: _checkBudget),
      goals: list('goals', SavingsGoal.fromJson, check: _checkGoal),
      subscriptions: list(
        'subscriptions',
        Subscription.fromJson,
        check: _checkSubscription,
      ),
      loans: list('loans', LoanItem.fromJson, check: _checkLoan),
      billSplits: list(
        'billSplits',
        BillSplit.fromJson,
        check: _checkBillSplit,
      ),
      assets: list('assets', AssetItem.fromJson, check: _checkAsset),
      templates: list(
        'templates',
        TransactionTemplate.fromJson,
        check: _checkTemplate,
      ),
      currency: optionalString('currency', 12),
      currencySymbol: optionalString('currencySymbol', 8),
    );

    if (data.accounts.isEmpty) {
      throw const FormatException(
        'This backup contains no accounts, so restoring it would erase your data and leave nothing. Nothing was imported.',
      );
    }

    // The file states how many records it holds; a different number means it was cut off or edited.
    final declared = map['counts'];
    if (declared != null) {
      if (declared is! Map) {
        throw const FormatException(
          'The record counts in this file are not valid.',
        );
      }
      final actual = data.counts;
      for (final k in _collectionKeys) {
        final d = declared[k];
        if (d != null && d is! int) {
          throw const FormatException(
            'The record counts in this file are not valid.',
          );
        }
        if (d is int && d != actual[k]) {
          throw FormatException(
            'This file lists $d ${labelOf(k)} but contains ${actual[k]}. '
            'It may have been cut off or edited, so nothing was imported.',
          );
        }
      }
    }

    final accountIds = data.accounts.map((a) => a.id).toSet();
    final orphanAcc = data.transactions
        .where(
          (t) =>
              !accountIds.contains(t.accountId) ||
              (t.toAccountId != null && !accountIds.contains(t.toAccountId)),
        )
        .length;
    if (orphanAcc > 0) {
      throw FormatException(
        '$orphanAcc transaction(s) refer to an account that is not in this backup, so it cannot be restored safely.',
      );
    }

    final exportedRaw = map['exportedAt'];
    return BackupParseResult(
      data,
      _integrityWarnings(data),
      version: version,
      exportedAt: exportedRaw is String ? DateTime.tryParse(exportedRaw) : null,
    );
  }

  /// Checks every value in a record, nested ones included: number range, text
  /// length, and that dates exist. Date fields are `date`, `…Date` and `…At`.
  /// When [trusted] is true (app-generated internal undo snapshots), length and
  /// year-range caps are skipped so valid user data can always be undone.
  static void _checkValues(
    Object? value, [
    String key = '',
    bool trusted = false,
    int depth = 0,
  ]) {
    if (depth > maxNestingDepth) {
      throw const FormatException('record is nested too deeply');
    }
    if (value is Map) {
      for (final e in value.entries) {
        _checkValues(e.value, '${e.key}', trusted, depth + 1);
      }
    } else if (value is List) {
      for (final v in value) {
        _checkValues(v, key, trusted, depth + 1);
      }
    } else if (value is num) {
      if (!value.isFinite || value.abs() > maxBalance) {
        // Colour and icon numbers are far below this bound.
        throw FormatException('$key is out of range');
      }
    } else if (value is String) {
      if (!trusted && value.length > ImportRules.maxTextLength) {
        throw FormatException('$key is too long');
      }
      final isDate =
          key == 'date' || key.endsWith('Date') || key.endsWith('At');
      if (isDate) {
        final parsed = ImportRules.parseIsoDate(value);
        if (parsed == null && (!trusted || DateTime.tryParse(value) == null)) {
          throw FormatException('$key is not a real date');
        }
      }
    }
  }

  static void _checkStringList(Object? value, String field) {
    if (value == null) return;
    if (value is! List || value.any((e) => e is! String)) {
      throw FormatException('$field must be a list of strings');
    }
  }

  static void _checkAccount(Map<String, dynamic> m, {bool trusted = false}) {
    final balance = m['balance'];
    if (balance is! num || !balance.isFinite || balance.abs() > maxBalance) {
      throw const FormatException('balance is missing or out of range');
    }
    if (!AccountType.values.any((e) => e.name == m['type'])) {
      throw FormatException('unknown account type "${m['type']}"');
    }
    if (!trusted && m['name'] is! String) {
      throw const FormatException('name must be text');
    }
  }

  static void _checkCategory(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final name = m['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const FormatException('category name is missing');
    }
  }

  static void _checkTransaction(
    Map<String, dynamic> m, {
    bool trusted = false,
  }) {
    final amount = m['amount'];
    if (amount is! num || !amount.isFinite || amount.abs() > maxAmount) {
      throw const FormatException('amount is missing or out of range');
    }
    if (!trusted && amount <= 0) {
      throw const FormatException('amount must be greater than zero');
    }
    if (!TransactionType.values.any((e) => e.name == m['type'])) {
      throw FormatException('unknown transaction type "${m['type']}"');
    }
    if (m['type'] == TransactionType.transfer.name) {
      final to = m['toAccountId'];
      if (to is! String || to.isEmpty || to == m['accountId']) {
        throw const FormatException(
          'transfer needs a different destination account',
        );
      }
    }
    if (!trusted) {
      _checkStringList(m['tags'], 'tags');
    }
  }

  static void _checkBudget(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final limit = m['limitAmount'];
    if (limit is! num || !limit.isFinite || limit <= 0 || limit > maxAmount) {
      throw const FormatException('limitAmount is missing or out of range');
    }
    final rollover = m['rolloverAmount'];
    if (rollover != null &&
        (rollover is! num ||
            !rollover.isFinite ||
            rollover.abs() > maxBalance)) {
      throw const FormatException('rolloverAmount is out of range');
    }
    if (!BudgetPeriod.values.any((e) => e.name == m['period'])) {
      throw FormatException('unknown budget period "${m['period']}"');
    }
    _checkStringList(m['categoryIds'], 'categoryIds');
  }

  static void _checkGoal(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final target = m['targetAmount'];
    if (target is! num ||
        !target.isFinite ||
        target <= 0 ||
        target > maxAmount) {
      throw const FormatException('targetAmount is missing or out of range');
    }
    final current = m['currentAmount'];
    if (current is! num ||
        !current.isFinite ||
        current < 0 ||
        current > maxBalance) {
      throw const FormatException('currentAmount is missing or out of range');
    }
    final contributions = m['contributions'];
    if (contributions != null) {
      if (contributions is! List) {
        throw const FormatException('contributions must be a list');
      }
      for (final c in contributions) {
        if (c is! Map) {
          throw const FormatException('contribution must be an object');
        }
        final id = c['id'];
        if (id is! String || id.isEmpty) {
          throw const FormatException('contribution is missing id');
        }
        final amount = c['amount'];
        if (amount is! num || !amount.isFinite || amount.abs() > maxAmount) {
          throw const FormatException(
            'contribution amount is missing or out of range',
          );
        }
      }
    }
  }

  static void _checkSubscription(
    Map<String, dynamic> m, {
    bool trusted = false,
  }) {
    if (trusted) return;
    final amount = m['amount'];
    if (amount is! num ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > maxAmount) {
      throw const FormatException('amount is missing or out of range');
    }
    if (!BillingCycle.values.any((e) => e.name == m['cycle'])) {
      throw FormatException('unknown billing cycle "${m['cycle']}"');
    }
    final billingDay = m['billingDay'];
    if (billingDay is! int || billingDay < 1 || billingDay > 31) {
      throw const FormatException('billingDay must be between 1 and 31');
    }
    final billingMonth = m['billingMonth'];
    if (billingMonth != null &&
        (billingMonth is! int || billingMonth < 1 || billingMonth > 12)) {
      throw const FormatException('billingMonth must be between 1 and 12');
    }
  }

  static void _checkLoan(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final amount = m['amount'];
    if (amount is! num ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > maxAmount) {
      throw const FormatException('amount is missing or out of range');
    }
    final remaining = m['remainingAmount'];
    if (remaining is! num ||
        !remaining.isFinite ||
        remaining < 0 ||
        remaining > maxAmount) {
      throw const FormatException('remainingAmount is missing or out of range');
    }
    if (!LoanType.values.any((e) => e.name == m['type'])) {
      throw FormatException('unknown loan type "${m['type']}"');
    }
    final payments = m['payments'];
    if (payments != null) {
      if (payments is! List) {
        throw const FormatException('payments must be a list');
      }
      for (final p in payments) {
        if (p is! Map) {
          throw const FormatException('payment must be an object');
        }
        final pAmt = p['amount'];
        if (pAmt is! num || !pAmt.isFinite || pAmt <= 0 || pAmt > maxAmount) {
          throw const FormatException(
            'payment amount is missing or out of range',
          );
        }
      }
    }
  }

  static void _checkBillSplit(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final total = m['totalAmount'];
    if (total is! num || !total.isFinite || total <= 0 || total > maxAmount) {
      throw const FormatException('totalAmount is missing or out of range');
    }
    final participants = m['participants'];
    if (participants != null) {
      if (participants is! List) {
        throw const FormatException('participants must be a list');
      }
      for (final p in participants) {
        if (p is! Map) {
          throw const FormatException('participant must be an object');
        }
        final id = p['id'];
        if (id is! String || id.isEmpty) {
          throw const FormatException('participant is missing id');
        }
        if (p['name'] is! String) {
          throw const FormatException('participant name must be text');
        }
        final owed = p['amountOwed'];
        if (owed is! num || !owed.isFinite || owed < 0 || owed > maxAmount) {
          throw const FormatException(
            'participant amountOwed is missing or out of range',
          );
        }
      }
    }
  }

  static void _checkAsset(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final value = m['value'];
    if (value is! num || !value.isFinite || value < 0 || value > maxBalance) {
      throw const FormatException('value is missing or out of range');
    }
    if (!AssetType.values.any((e) => e.name == m['type'])) {
      throw FormatException('unknown asset type "${m['type']}"');
    }
  }

  static void _checkTemplate(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final amount = m['amount'];
    if (amount is! num ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > maxAmount) {
      throw const FormatException('amount is missing or out of range');
    }
    final type = m['type'];
    if (type != TransactionType.expense.name &&
        type != TransactionType.income.name) {
      throw FormatException('invalid template type "$type"');
    }
  }

  static List<String> _integrityWarnings(BackupData d) {
    final warnings = <String>[];
    final accountIds = d.accounts.map((a) => a.id).toSet();
    final categoryIds = d.categories.map((c) => c.id).toSet();

    if (d.categories.isNotEmpty) {
      final orphanCat = d.transactions
          .where(
            (t) =>
                t.type != TransactionType.transfer &&
                !categoryIds.contains(t.categoryId),
          )
          .length;
      if (orphanCat > 0) {
        warnings.add(
          '$orphanCat transaction(s) reference a category that is not in the backup.',
        );
      }
      final badBudgets = d.budgets
          .where((b) => b.categoryIds.any((id) => !categoryIds.contains(id)))
          .length;
      if (badBudgets > 0) {
        warnings.add(
          '$badBudgets budget(s) include a category that is not in the backup.',
        );
      }
    }
    final badSubs = d.subscriptions
        .where(
          (s) =>
              !accountIds.contains(s.accountId) ||
              (d.categories.isNotEmpty && !categoryIds.contains(s.categoryId)),
        )
        .length;
    if (badSubs > 0) {
      warnings.add(
        '$badSubs subscription(s) refer to an account or category that is not in the backup.',
      );
    }
    final negative = d.transactions.where((t) => t.amount < 0).length;
    if (negative > 0) {
      warnings.add('$negative transaction(s) have a negative amount.');
    }
    final oddDates = d.transactions
        .where((t) => t.date.year < 1990 || t.date.year > 2100)
        .length;
    if (oddDates > 0) {
      warnings.add(
        '$oddDates transaction(s) have a date before 1990 or after 2100.',
      );
    }
    return warnings;
  }
}
