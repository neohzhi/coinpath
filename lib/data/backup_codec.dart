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

  static BackupParseResult decode(String text) {
    try {
      return _decode(text);
    } on FormatException {
      rethrow;
    } catch (_) {
      // A wrongly-typed value must read as "bad file", never as a crash.
      throw const FormatException(
        'This file contains unexpected or damaged values, so nothing was imported.',
      );
    }
  }

  static BackupParseResult _decode(String text) {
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

    List<T> list<T>(
      String key,
      T Function(Map<String, dynamic>) fromJson, {
      void Function(Map<String, dynamic>)? check,
    }) {
      final raw = map[key];
      if (raw == null) return <T>[];
      if (raw is! List) {
        throw FormatException('"${labelOf(key)}" must be a list.');
      }
      final out = <T>[];
      final seen = <String>{};
      for (var i = 0; i < raw.length; i++) {
        final Map<String, dynamic> m;
        try {
          m = Map<String, dynamic>.from(raw[i] as Map);
          _checkValues(m);
          check?.call(m);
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
      categories: list('categories', Category.fromJson),
      transactions: list(
        'transactions',
        TransactionItem.fromJson,
        check: _checkTransaction,
      ),
      budgets: list('budgets', Budget.fromJson),
      goals: list('goals', SavingsGoal.fromJson),
      subscriptions: list('subscriptions', Subscription.fromJson),
      loans: list('loans', LoanItem.fromJson),
      billSplits: list('billSplits', BillSplit.fromJson),
      assets: list('assets', AssetItem.fromJson),
      templates: list('templates', TransactionTemplate.fromJson),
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
  static void _checkValues(Object? value, [String key = '']) {
    if (value is Map) {
      for (final e in value.entries) {
        _checkValues(e.value, '${e.key}');
      }
    } else if (value is List) {
      for (final v in value) {
        _checkValues(v, key);
      }
    } else if (value is num) {
      if (!value.isFinite || value.abs() > maxBalance) {
        // Colour and icon numbers are far below this bound.
        throw FormatException('$key is out of range');
      }
    } else if (value is String) {
      if (value.length > ImportRules.maxTextLength) {
        throw FormatException('$key is too long');
      }
      final isDate =
          key == 'date' || key.endsWith('Date') || key.endsWith('At');
      if (isDate && ImportRules.parseIsoDate(value) == null) {
        throw FormatException('$key is not a real date');
      }
    }
  }

  static void _checkAccount(Map<String, dynamic> m) {
    final balance = m['balance'];
    if (balance is! num || !balance.isFinite || balance.abs() > maxBalance) {
      throw const FormatException('balance is missing or out of range');
    }
    if (!AccountType.values.any((e) => e.name == m['type'])) {
      throw FormatException('unknown account type "${m['type']}"');
    }
  }

  static void _checkTransaction(Map<String, dynamic> m) {
    final amount = m['amount'];
    if (amount is! num || !amount.isFinite || amount.abs() > maxAmount) {
      throw const FormatException('amount is missing or out of range');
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
