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

/// Machine-readable backup restore warning codes.
enum BackupWarningCode {
  orphanCategoryTransactions,
  orphanCategoryBudgets,
  invalidSubscriptionReference,
  negativeTransactionAmounts,
  oddTransactionDates,
}

/// Plain, isolate-safe non-fatal backup observation localized in the UI layer.
class BackupWarning {
  const BackupWarning(this.code, this.count);

  final BackupWarningCode code;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is BackupWarning && other.code == code && other.count == count;

  @override
  int get hashCode => Object.hash(code, count);

  @override
  String toString() => 'BackupWarning(${code.name}, count: $count)';
}

/// Machine-readable backup validation failure codes.
enum BackupErrorCode {
  unexpectedValues,
  invalidJson,
  notJsonObject,
  differentApp,
  invalidVersion,
  newerSchema,
  noCoinpathData,
  incompleteBackup,
  collectionNotList,
  tooManyRecords,
  duplicateId,
  invalidRecord,
  damagedRecord,
  invalidHeaderField,
  noAccounts,
  invalidCounts,
  countMismatch,
  orphanAccountReference,
}

/// Machine-readable reason codes for [BackupErrorCode.invalidRecord].
enum BackupRecordReason {
  missingId,
  nestedTooDeeply,
  outOfRange,
  tooLong,
  invalidDate,
  mustBeStringList,
  missingOrOutOfRange,
  mustBeGreaterThanZero,
  unknownType,
  mustBeText,
  categoryNameMissing,
  transferNeedsDistinctDestination,
  unknownBudgetPeriod,
  mustBeList,
  mustBeObject,
  contributionMissingId,
  unknownBillingCycle,
  billingDayOutOfRange,
  billingMonthOutOfRange,
  unknownLoanType,
  participantMissingId,
  participantNameMustBeText,
  unknownAssetType,
  invalidTemplateType,
}

/// Typed [FormatException] thrown by [BackupCodec.decode]. Plain immutable
/// data so it crosses isolate boundaries cleanly.
class BackupFormatException implements FormatException {
  const BackupFormatException(
    this.code, {
    this.collectionKey,
    this.missingCollections = const [],
    this.recordNumber,
    this.field,
    this.value,
    this.reason,
    this.schemaVersion,
    this.limit,
    this.expectedCount,
    this.actualCount,
    this.count,
    this.duplicateId,
    this.source,
    this.offset,
  });

  final BackupErrorCode code;
  final String? collectionKey;
  final List<String> missingCollections;
  final int? recordNumber;
  final String? field;
  final String? value;
  final BackupRecordReason? reason;
  final int? schemaVersion;
  final int? limit;
  final int? expectedCount;
  final int? actualCount;
  final int? count;
  final String? duplicateId;

  @override
  String get message => reason?.name ?? code.name;

  @override
  final Object? source;

  @override
  final int? offset;

  @override
  String toString() =>
      'BackupFormatException(${code.name}, collection: $collectionKey, record: $recordNumber, field: $field, reason: ${reason?.name})';
}

class _RecordFormatException implements Exception {
  const _RecordFormatException(this.reason, {this.field, this.value});

  final BackupRecordReason reason;
  final String? field;
  final String? value;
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
  final List<BackupWarning> warnings;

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
    } on BackupFormatException {
      rethrow;
    } catch (_) {
      // A wrongly-typed value must read as "bad file", never as a crash.
      throw const BackupFormatException(BackupErrorCode.unexpectedValues);
    }
  }

  static BackupParseResult _decode(String text, {bool trusted = false}) {
    final dynamic root;
    try {
      root = jsonDecode(text.startsWith('\uFEFF') ? text.substring(1) : text);
    } catch (_) {
      throw const BackupFormatException(BackupErrorCode.invalidJson);
    }
    if (root is! Map) {
      throw const BackupFormatException(BackupErrorCode.notJsonObject);
    }
    final map = Map<String, dynamic>.from(root);

    final app = map['app'];
    if (app != null && app != appId) {
      throw const BackupFormatException(BackupErrorCode.differentApp);
    }
    final rawVersion = map['schemaVersion'];
    if (rawVersion != null && (rawVersion is! int || rawVersion < 1)) {
      throw const BackupFormatException(BackupErrorCode.invalidVersion);
    }
    final version = (rawVersion as int?) ?? 1;
    if (version > schemaVersion) {
      throw BackupFormatException(
        BackupErrorCode.newerSchema,
        schemaVersion: version,
      );
    }
    if (!_collectionKeys.any(map.containsKey)) {
      throw const BackupFormatException(BackupErrorCode.noCoinpathData);
    }

    // Completeness: a file always carries every collection. A missing one means
    // the file was cut off or edited; restoring it would silently erase that data.
    final missing = [
      for (final k in _collectionKeys)
        if (map[k] == null) k,
    ];
    if (missing.isNotEmpty) {
      throw BackupFormatException(
        BackupErrorCode.incompleteBackup,
        missingCollections: missing,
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
        throw BackupFormatException(
          BackupErrorCode.collectionNotList,
          collectionKey: key,
        );
      }
      totalRecords += raw.length;
      if (!trusted && totalRecords > maxTotalRecords) {
        throw const BackupFormatException(
          BackupErrorCode.tooManyRecords,
          limit: maxTotalRecords,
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
            throw const _RecordFormatException(BackupRecordReason.missingId);
          }
          if (!seen.add(id)) {
            throw BackupFormatException(
              BackupErrorCode.duplicateId,
              collectionKey: key,
              duplicateId: id,
            );
          }
          out.add(fromJson(m));
        } on BackupFormatException catch (e) {
          if (e.code == BackupErrorCode.duplicateId) rethrow;
          rethrow;
        } on _RecordFormatException catch (e) {
          throw BackupFormatException(
            BackupErrorCode.invalidRecord,
            collectionKey: key,
            recordNumber: i + 1,
            field: e.field,
            value: e.value,
            reason: e.reason,
          );
        } catch (_) {
          throw BackupFormatException(
            BackupErrorCode.damagedRecord,
            collectionKey: key,
            recordNumber: i + 1,
          );
        }
      }
      return out;
    }

    String? optionalString(String key, int maxLength) {
      final v = map[key];
      if (v == null) return null;
      if (v is! String || v.trim().isEmpty || v.length > maxLength) {
        throw BackupFormatException(
          BackupErrorCode.invalidHeaderField,
          field: key,
        );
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
      throw const BackupFormatException(BackupErrorCode.noAccounts);
    }

    // The file states how many records it holds; a different number means it was cut off or edited.
    final declared = map['counts'];
    if (declared != null) {
      if (declared is! Map) {
        throw const BackupFormatException(BackupErrorCode.invalidCounts);
      }
      final actual = data.counts;
      for (final k in _collectionKeys) {
        final d = declared[k];
        if (d != null && d is! int) {
          throw const BackupFormatException(BackupErrorCode.invalidCounts);
        }
        if (d is int && d != actual[k]) {
          throw BackupFormatException(
            BackupErrorCode.countMismatch,
            collectionKey: k,
            expectedCount: d,
            actualCount: actual[k],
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
      throw BackupFormatException(
        BackupErrorCode.orphanAccountReference,
        count: orphanAcc,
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
      throw const _RecordFormatException(BackupRecordReason.nestedTooDeeply);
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
        throw _RecordFormatException(BackupRecordReason.outOfRange, field: key);
      }
    } else if (value is String) {
      if (!trusted && value.length > ImportRules.maxTextLength) {
        throw _RecordFormatException(BackupRecordReason.tooLong, field: key);
      }
      final isDate =
          key == 'date' || key.endsWith('Date') || key.endsWith('At');
      if (isDate) {
        final parsed = ImportRules.parseIsoDate(value);
        if (parsed == null && (!trusted || DateTime.tryParse(value) == null)) {
          throw _RecordFormatException(
            BackupRecordReason.invalidDate,
            field: key,
          );
        }
      }
    }
  }

  static void _checkStringList(Object? value, String field) {
    if (value == null) return;
    if (value is! List || value.any((e) => e is! String)) {
      throw _RecordFormatException(
        BackupRecordReason.mustBeStringList,
        field: field,
      );
    }
  }

  static void _checkAccount(Map<String, dynamic> m, {bool trusted = false}) {
    final balance = m['balance'];
    if (balance is! num || !balance.isFinite || balance.abs() > maxBalance) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'balance',
      );
    }
    if (!AccountType.values.any((e) => e.name == m['type'])) {
      throw _RecordFormatException(
        BackupRecordReason.unknownType,
        field: 'account',
        value: '${m['type']}',
      );
    }
    if (!trusted && m['name'] is! String) {
      throw const _RecordFormatException(
        BackupRecordReason.mustBeText,
        field: 'name',
      );
    }
  }

  static void _checkCategory(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final name = m['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const _RecordFormatException(
        BackupRecordReason.categoryNameMissing,
      );
    }
  }

  static void _checkTransaction(
    Map<String, dynamic> m, {
    bool trusted = false,
  }) {
    final amount = m['amount'];
    if (amount is! num || !amount.isFinite || amount.abs() > maxAmount) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'amount',
      );
    }
    if (!trusted && amount <= 0) {
      throw const _RecordFormatException(
        BackupRecordReason.mustBeGreaterThanZero,
        field: 'amount',
      );
    }
    if (!TransactionType.values.any((e) => e.name == m['type'])) {
      throw _RecordFormatException(
        BackupRecordReason.unknownType,
        field: 'transaction',
        value: '${m['type']}',
      );
    }
    if (m['type'] == TransactionType.transfer.name) {
      final to = m['toAccountId'];
      if (to is! String || to.isEmpty || to == m['accountId']) {
        throw const _RecordFormatException(
          BackupRecordReason.transferNeedsDistinctDestination,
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
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'limitAmount',
      );
    }
    final rollover = m['rolloverAmount'];
    if (rollover != null &&
        (rollover is! num ||
            !rollover.isFinite ||
            rollover.abs() > maxBalance)) {
      throw const _RecordFormatException(
        BackupRecordReason.outOfRange,
        field: 'rolloverAmount',
      );
    }
    if (!BudgetPeriod.values.any((e) => e.name == m['period'])) {
      throw _RecordFormatException(
        BackupRecordReason.unknownBudgetPeriod,
        value: '${m['period']}',
      );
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
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'targetAmount',
      );
    }
    final current = m['currentAmount'];
    if (current is! num ||
        !current.isFinite ||
        current < 0 ||
        current > maxBalance) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'currentAmount',
      );
    }
    final contributions = m['contributions'];
    if (contributions != null) {
      if (contributions is! List) {
        throw const _RecordFormatException(
          BackupRecordReason.mustBeList,
          field: 'contributions',
        );
      }
      for (final c in contributions) {
        if (c is! Map) {
          throw const _RecordFormatException(
            BackupRecordReason.mustBeObject,
            field: 'contribution',
          );
        }
        final id = c['id'];
        if (id is! String || id.isEmpty) {
          throw const _RecordFormatException(
            BackupRecordReason.contributionMissingId,
          );
        }
        final amount = c['amount'];
        if (amount is! num || !amount.isFinite || amount.abs() > maxAmount) {
          throw const _RecordFormatException(
            BackupRecordReason.missingOrOutOfRange,
            field: 'contribution.amount',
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
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'amount',
      );
    }
    if (!BillingCycle.values.any((e) => e.name == m['cycle'])) {
      throw _RecordFormatException(
        BackupRecordReason.unknownBillingCycle,
        value: '${m['cycle']}',
      );
    }
    final billingDay = m['billingDay'];
    if (billingDay is! int || billingDay < 1 || billingDay > 31) {
      throw const _RecordFormatException(
        BackupRecordReason.billingDayOutOfRange,
      );
    }
    final billingMonth = m['billingMonth'];
    if (billingMonth != null &&
        (billingMonth is! int || billingMonth < 1 || billingMonth > 12)) {
      throw const _RecordFormatException(
        BackupRecordReason.billingMonthOutOfRange,
      );
    }
  }

  static void _checkLoan(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final amount = m['amount'];
    if (amount is! num ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > maxAmount) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'amount',
      );
    }
    final remaining = m['remainingAmount'];
    if (remaining is! num ||
        !remaining.isFinite ||
        remaining < 0 ||
        remaining > maxAmount) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'remainingAmount',
      );
    }
    if (!LoanType.values.any((e) => e.name == m['type'])) {
      throw _RecordFormatException(
        BackupRecordReason.unknownLoanType,
        value: '${m['type']}',
      );
    }
    final payments = m['payments'];
    if (payments != null) {
      if (payments is! List) {
        throw const _RecordFormatException(
          BackupRecordReason.mustBeList,
          field: 'payments',
        );
      }
      for (final p in payments) {
        if (p is! Map) {
          throw const _RecordFormatException(
            BackupRecordReason.mustBeObject,
            field: 'payment',
          );
        }
        final pAmt = p['amount'];
        if (pAmt is! num || !pAmt.isFinite || pAmt <= 0 || pAmt > maxAmount) {
          throw const _RecordFormatException(
            BackupRecordReason.missingOrOutOfRange,
            field: 'payment.amount',
          );
        }
      }
    }
  }

  static void _checkBillSplit(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final total = m['totalAmount'];
    if (total is! num || !total.isFinite || total <= 0 || total > maxAmount) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'totalAmount',
      );
    }
    final participants = m['participants'];
    if (participants != null) {
      if (participants is! List) {
        throw const _RecordFormatException(
          BackupRecordReason.mustBeList,
          field: 'participants',
        );
      }
      for (final p in participants) {
        if (p is! Map) {
          throw const _RecordFormatException(
            BackupRecordReason.mustBeObject,
            field: 'participant',
          );
        }
        final id = p['id'];
        if (id is! String || id.isEmpty) {
          throw const _RecordFormatException(
            BackupRecordReason.participantMissingId,
          );
        }
        if (p['name'] is! String) {
          throw const _RecordFormatException(
            BackupRecordReason.participantNameMustBeText,
          );
        }
        final owed = p['amountOwed'];
        if (owed is! num || !owed.isFinite || owed < 0 || owed > maxAmount) {
          throw const _RecordFormatException(
            BackupRecordReason.missingOrOutOfRange,
            field: 'participant.amountOwed',
          );
        }
      }
    }
  }

  static void _checkAsset(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final value = m['value'];
    if (value is! num || !value.isFinite || value < 0 || value > maxBalance) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'value',
      );
    }
    if (!AssetType.values.any((e) => e.name == m['type'])) {
      throw _RecordFormatException(
        BackupRecordReason.unknownAssetType,
        value: '${m['type']}',
      );
    }
  }

  static void _checkTemplate(Map<String, dynamic> m, {bool trusted = false}) {
    if (trusted) return;
    final amount = m['amount'];
    if (amount is! num ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > maxAmount) {
      throw const _RecordFormatException(
        BackupRecordReason.missingOrOutOfRange,
        field: 'amount',
      );
    }
    final type = m['type'];
    if (type != TransactionType.expense.name &&
        type != TransactionType.income.name) {
      throw _RecordFormatException(
        BackupRecordReason.invalidTemplateType,
        value: '$type',
      );
    }
  }

  static List<BackupWarning> _integrityWarnings(BackupData d) {
    final warnings = <BackupWarning>[];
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
          BackupWarning(
            BackupWarningCode.orphanCategoryTransactions,
            orphanCat,
          ),
        );
      }
      final badBudgets = d.budgets
          .where((b) => b.categoryIds.any((id) => !categoryIds.contains(id)))
          .length;
      if (badBudgets > 0) {
        warnings.add(
          BackupWarning(BackupWarningCode.orphanCategoryBudgets, badBudgets),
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
        BackupWarning(BackupWarningCode.invalidSubscriptionReference, badSubs),
      );
    }
    final negative = d.transactions.where((t) => t.amount < 0).length;
    if (negative > 0) {
      warnings.add(
        BackupWarning(BackupWarningCode.negativeTransactionAmounts, negative),
      );
    }
    final oddDates = d.transactions
        .where((t) => t.date.year < 1990 || t.date.year > 2100)
        .length;
    if (oddDates > 0) {
      warnings.add(
        BackupWarning(BackupWarningCode.oddTransactionDates, oddDates),
      );
    }
    return warnings;
  }
}
