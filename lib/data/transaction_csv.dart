import 'package:coinpath/data/import_rules.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/core/utils/money.dart';

/// Machine-readable parse failures thrown by [TransactionCsv.parseCsv].
enum CsvParseErrorCode { tooManyRows, unclosedQuote }

/// Typed [FormatException] thrown by [TransactionCsv.parseCsv]. Plain data so
/// it crosses isolate boundaries cleanly.
class CsvParseException implements FormatException {
  const CsvParseException(this.code, {this.limit, this.source, this.offset});

  final CsvParseErrorCode code;
  final int? limit;

  @override
  String get message => code.name;

  @override
  final Object? source;

  @override
  final int? offset;

  @override
  String toString() => limit == null
      ? 'CsvParseException(${code.name})'
      : 'CsvParseException(${code.name}, limit: $limit)';
}

/// Machine-readable codes for CSV import refusals and skipped rows.
enum CsvIssueCode {
  notTextCsv,
  unclosedQuote,
  tooManyRows,
  missingRequiredColumn,
  noAccounts,
  extraValues,
  textTooLongOrTooManyTags,
  invalidAmount,
  amountTooLarge,
  invalidDate,
  invalidTransferDestination,
}

/// Plain, isolate-safe description of a CSV refusal or skipped row.
class CsvSkipIssue {
  const CsvSkipIssue(
    this.code, {
    this.row,
    this.column,
    this.value,
    this.limit,
    this.rowCount,
  });

  final CsvIssueCode code;
  final int? row;
  final String? column;
  final String? value;
  final int? limit;
  final int? rowCount;

  @override
  bool operator ==(Object other) =>
      other is CsvSkipIssue &&
      other.code == code &&
      other.row == row &&
      other.column == column &&
      other.value == value &&
      other.limit == limit &&
      other.rowCount == rowCount;

  @override
  int get hashCode => Object.hash(code, row, column, value, limit, rowCount);

  @override
  String toString() =>
      'CsvSkipIssue(${code.name}, row: $row, column: $column, value: $value, limit: $limit, rowCount: $rowCount)';
}

/// Outcome of a CSV import. Nothing is written by the parser itself; the
/// caller decides what to do with [transactions].
class CsvImportResult {
  const CsvImportResult({
    required this.transactions,
    required this.skipped,
    required this.defaultedAccount,
    required this.defaultedCategory,
    this.duplicates = 0,
    this.defaultedDate = 0,
    this.signInferred = 0,
    this.signInferenceUnavailable = false,
    this.headers = const [],
  });

  final List<TransactionItem> transactions;

  /// Typed refusal or per-row skip reasons, localized in the UI layer.
  final List<CsvSkipIssue> skipped;

  /// Rows whose account name was not recognised and fell back to the first account.
  final int defaultedAccount;

  /// Rows whose category name was not recognised and fell back to a default.
  final int defaultedCategory;

  /// Rows with an empty date, imported as today.
  final int defaultedDate;

  /// Rows left out because the app already has an identical transaction
  /// (importing the same file twice must not double everything).
  final int duplicates;

  /// Rows without a recognisable Type whose income/expense was taken from the
  /// sign of the amount (only done when the file mixes + and - amounts).
  final int signInferred;

  /// Rows had no usable Type and all amounts share one sign, so they were
  /// imported as expenses; the caller should tell the user.
  final bool signInferenceUnavailable;

  /// Normalised column names found in the file.
  final List<String> headers;

  bool get hasIssues =>
      skipped.isNotEmpty ||
      defaultedAccount > 0 ||
      defaultedCategory > 0 ||
      duplicates > 0 ||
      defaultedDate > 0 ||
      signInferred > 0;
}

class TransactionCsv {
  TransactionCsv._();

  /// Guards against files that would freeze the app or distort every balance.
  static const int maxRows = 20000;
  static const double maxAmount = 1e12;

  // ---------------------------------------------------------------- export

  static const String _header =
      'ID,Date,Time,Type,Title,Amount,Account,ToAccount,Category,Notes,Tags,Person,Place';

  /// RFC 4180 CSV with a UTF-8 BOM so Excel opens non-Latin text correctly.
  /// Text cells that start with `= + - @` are prefixed with `'` so spreadsheet
  /// apps cannot execute them as formulas (CSV injection).
  static String exportTransactionsToCsv({
    required List<TransactionItem> transactions,
    required List<Account> accounts,
    required List<Category> categories,
  }) {
    final accountNames = {for (final a in accounts) a.id: a.name};
    final categoryNames = {for (final c in categories) c.id: c.name};

    final out = StringBuffer('\uFEFF')
      ..write(_header)
      ..write('\r\n');

    for (final tx in transactions) {
      final d = tx.date;
      final row = [
        _text(tx.id),
        '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}',
        '${_two(d.hour)}:${_two(d.minute)}',
        tx.type.name,
        _text(tx.title),
        tx.amount.toStringAsFixed(2),
        _text(accountNames[tx.accountId] ?? tx.accountId),
        _text(
          tx.toAccountId == null
              ? ''
              : (accountNames[tx.toAccountId] ?? tx.toAccountId!),
        ),
        _text(categoryNames[tx.categoryId] ?? tx.categoryId),
        _text(tx.notes),
        _text(tx.tags.join(';')),
        _text(tx.person ?? ''),
        _text(tx.place ?? ''),
      ];
      out
        ..write(row.join(','))
        ..write('\r\n');
    }
    return out.toString();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _text(String v) {
    var s = v;
    if (s.isNotEmpty) {
      final trimmed = s.trimLeft();
      if ('\t\r\n'.contains(s[0]) ||
          (trimmed.isNotEmpty && '=+-@'.contains(trimmed[0]))) {
        s = "'$s";
      }
    }
    return _quote(s);
  }

  static String _quote(String s) {
    if (s.contains(',') ||
        s.contains('"') ||
        s.contains('\n') ||
        s.contains('\r')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }

  static String _unguard(String s) {
    if (s.length > 1 && s[0] == "'") {
      final rest = s.substring(1);
      final trimmed = rest.trimLeft();
      if ('\t\r\n'.contains(rest[0]) ||
          (trimmed.isNotEmpty && '=+-@'.contains(trimmed[0]))) {
        return rest;
      }
    }
    return s;
  }

  // ---------------------------------------------------------------- import

  /// Parses CSV text into transactions.
  ///
  /// Column names are matched case-insensitively and ignoring spaces/underscores
  /// (`To Account`, `to_account`, `ToAccount`). Delimiter (`,` `;` or tab) is
  /// auto-detected. Rows that cannot be understood are skipped and reported
  /// in [CsvImportResult.skipped] rather than imported as zero-value junk.
  static CsvImportResult importTransactionsFromCsv({
    required String csvString,
    required List<Account> accounts,
    required List<Category> categories,
    List<TransactionItem> existing = const [],
  }) {
    CsvImportResult refuse(CsvSkipIssue issue) => CsvImportResult(
      transactions: const [],
      skipped: [issue],
      defaultedAccount: 0,
      defaultedCategory: 0,
    );

    // Binary files (a renamed photo or spreadsheet) contain NUL characters.
    if (csvString.contains('\u0000')) {
      return refuse(const CsvSkipIssue(CsvIssueCode.notTextCsv));
    }
    final List<List<String>> rows;
    try {
      rows = parseCsv(csvString, maxRows: maxRows + 1);
    } on CsvParseException catch (e) {
      return refuse(switch (e.code) {
        CsvParseErrorCode.tooManyRows => CsvSkipIssue(
          CsvIssueCode.tooManyRows,
          limit: e.limit,
        ),
        CsvParseErrorCode.unclosedQuote => const CsvSkipIssue(
          CsvIssueCode.unclosedQuote,
        ),
      });
    } on FormatException {
      return refuse(const CsvSkipIssue(CsvIssueCode.unclosedQuote));
    }
    if (rows.length < 2) {
      return const CsvImportResult(
        transactions: [],
        skipped: [],
        defaultedAccount: 0,
        defaultedCategory: 0,
      );
    }
    if (rows.length - 1 > maxRows) {
      return refuse(
        CsvSkipIssue(
          CsvIssueCode.tooManyRows,
          rowCount: rows.length - 1,
          limit: maxRows,
        ),
      );
    }

    final header = rows.first.map(_norm).toList();
    int col(List<String> names) {
      for (final n in names) {
        final i = header.indexOf(_norm(n));
        if (i != -1) return i;
      }
      return -1;
    }

    final idIdx = col(['id']);
    final titleIdx = col(['title', 'name', 'payee', 'description']);
    final amountIdx = col(['amount', 'value', 'price']);
    final typeIdx = col(['type', 'transaction type']);
    final dateIdx = col(['date', 'timestamp', 'datetime']);
    final timeIdx = col(['time']);
    final accountIdx = col(['account', 'account name']);
    final toAccountIdx = col(['to account', 'toaccount', 'destination']);
    final categoryIdx = col(['category', 'category name']);
    final notesIdx = col(['notes', 'memo', 'comment']);
    final tagsIdx = col(['tags', 'tag', 'labels']);
    final personIdx = col(['person', 'people']);
    final placeIdx = col(['place', 'location']);

    String cell(List<String> r, int idx) =>
        idx >= 0 && idx < r.length ? r[idx].trim() : '';

    // Both are required: a list with only an amount column (customers, prices)
    // is not a list of transactions.
    if (dateIdx == -1 || amountIdx == -1) {
      return refuse(
        CsvSkipIssue(
          CsvIssueCode.missingRequiredColumn,
          column: dateIdx == -1 ? 'Date' : 'Amount',
        ),
      );
    }

    final accountByKey = <String, String>{};
    for (final a in accounts) {
      accountByKey[a.name.trim().toLowerCase()] = a.id;
      accountByKey[a.id.toLowerCase()] = a.id;
    }
    final categoryByKey = <String, String>{};
    final categoryByKeyAndPolarity = <(String, bool), String>{};
    for (final c in categories) {
      final key = c.name.trim().toLowerCase();
      categoryByKey[key] = c.id;
      categoryByKey[c.id.toLowerCase()] = c.id;
      categoryByKeyAndPolarity[(key, c.isIncome)] = c.id;
    }
    String? defaultCategory(bool income) {
      final preferredId = income ? 'cat_other_income' : 'cat_other';
      for (final c in categories) {
        if (c.id == preferredId) return c.id;
      }
      for (final c in categories) {
        if (c.isIncome == income) return c.id;
      }
      return categories.isNotEmpty ? categories.first.id : null;
    }

    final defaultAccountId = accounts.isNotEmpty ? accounts.first.id : null;
    if (defaultAccountId == null) {
      return refuse(const CsvSkipIssue(CsvIssueCode.noAccounts));
    }

    // Infer file-wide DD/MM vs MM/DD order before parsing individual rows.
    final slashDate = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{4})');
    var sawDayFirst = false;
    var sawMonthFirst = false;
    for (var i = 1; i < rows.length; i++) {
      final m = slashDate.firstMatch(cell(rows[i], dateIdx));
      if (m == null) continue;
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (a > 12 && b <= 12) sawDayFirst = true;
      if (b > 12 && a <= 12) sawMonthFirst = true;
    }
    final monthFirst = sawMonthFirst && !sawDayFirst;

    // ---- pass 1: understand every row (signed amount kept for type inference)
    final skipped = <CsvSkipIssue>[];
    final parsed = <_Row>[];
    var hasPositive = false;
    var hasNegative = false;
    var defaultedDate = 0;
    for (var i = 1; i < rows.length; i++) {
      final r = rows[i];
      final n =
          i + 1; // 1-based line number incl. header, for user-facing messages

      // Extra values mean the columns have shifted (usually an unquoted comma),
      // so every value after that point would be read from the wrong column.
      if (r.skip(header.length).any((c) => c.trim().isNotEmpty)) {
        skipped.add(CsvSkipIssue(CsvIssueCode.extraValues, row: n));
        continue;
      }
      final overLong =
          [
            titleIdx,
            personIdx,
            placeIdx,
          ].any((c) => cell(r, c).length > ImportRules.maxLabelLength) ||
          r.any((c) => c.length > ImportRules.maxTextLength);
      final tagList = _splitTags(cell(r, tagsIdx));
      if (overLong ||
          tagList.length > ImportRules.maxTags ||
          tagList.any((t) => t.length > ImportRules.maxLabelLength)) {
        skipped.add(
          CsvSkipIssue(CsvIssueCode.textTooLongOrTooManyTags, row: n),
        );
        continue;
      }

      final amount = Money.parse(cell(r, amountIdx));
      if (amount == null || Money.toMinor(amount) == 0) {
        skipped.add(CsvSkipIssue(CsvIssueCode.invalidAmount, row: n));
        continue;
      }
      if (amount.abs() > maxAmount) {
        skipped.add(CsvSkipIssue(CsvIssueCode.amountTooLarge, row: n));
        continue;
      }

      final dateText = cell(r, dateIdx);
      var date = _parseDate(dateText, monthFirst: monthFirst);
      if (dateText.isNotEmpty && date == null) {
        skipped.add(
          CsvSkipIssue(
            CsvIssueCode.invalidDate,
            row: n,
            value: _clip(dateText),
          ),
        );
        continue;
      }
      final missingDate = date == null;
      if (missingDate) defaultedDate++;
      date ??= DateTime.now();
      final time = _parseTime(cell(r, timeIdx));
      if (time != null &&
          (missingDate ||
              (date.hour == 0 &&
                  date.minute == 0 &&
                  !dateText.contains(':')))) {
        date = DateTime(date.year, date.month, date.day, time.$1, time.$2);
      }

      final typeText = cell(r, typeIdx).toLowerCase();
      TransactionType? type;
      if (typeText.contains('income')) {
        type = TransactionType.income;
      } else if (typeText.contains('transfer')) {
        type = TransactionType.transfer;
      } else if (typeText.contains('expense')) {
        type = TransactionType.expense;
      }
      if (type == null) {
        if (amount < 0) hasNegative = true;
        if (amount > 0) hasPositive = true;
      }
      parsed.add(_Row(n, r, amount, date, type));
    }

    // Bank exports often have no Type column and use "-12.50" / "+2000.00".
    // Use the sign only when the file really mixes both; otherwise keep the
    // old behaviour (expense) and tell the caller.
    final useSign = hasPositive && hasNegative;
    var signInferred = 0;
    var needsDefaultType = false;

    // ---- existing transactions, counted, so re-importing a file adds nothing twice
    final existingFpById = <String, String>{};
    final existingCounts = <String, int>{};
    for (final t in existing) {
      final k = _fingerprint(
        t.type,
        t.amount,
        t.accountId,
        t.toAccountId,
        t.date,
        t.title,
      );
      existingFpById[t.id] = k;
      existingCounts[k] = (existingCounts[k] ?? 0) + 1;
    }
    final matchedExistingIds = <String>{};

    // ---- pass 2: build transactions
    final imported = <TransactionItem>[];
    var defaultedAccount = 0;
    var defaultedCategory = 0;
    var duplicates = 0;

    for (final row in parsed) {
      final r = row.cells;
      final n = row.line;

      var type = row.type;
      if (type == null) {
        if (useSign) {
          type = row.amount < 0
              ? TransactionType.expense
              : TransactionType.income;
          signInferred++;
        } else {
          type = TransactionType.expense;
          needsDefaultType = true;
        }
      }

      var accountId = accountByKey[_unguard(cell(r, accountIdx)).toLowerCase()];
      if (accountId == null) {
        accountId = defaultAccountId;
        defaultedAccount++;
      }

      String? toAccountId;
      if (type == TransactionType.transfer) {
        toAccountId =
            accountByKey[_unguard(cell(r, toAccountIdx)).toLowerCase()];
        if (toAccountId == null || toAccountId == accountId) {
          // A transfer without a distinct destination would debit one account
          // and credit nothing, silently corrupting balances.
          skipped.add(
            CsvSkipIssue(CsvIssueCode.invalidTransferDestination, row: n),
          );
          continue;
        }
      }

      final catKey = _unguard(cell(r, categoryIdx)).toLowerCase();
      var categoryId =
          categoryByKeyAndPolarity[(catKey, type == TransactionType.income)] ??
          categoryByKey[catKey];
      if (categoryId == null) {
        categoryId =
            defaultCategory(type == TransactionType.income) ?? 'general';
        if (type != TransactionType.transfer) defaultedCategory++;
      }

      final title = _unguard(cell(r, titleIdx));
      final person = _unguard(cell(r, personIdx));
      final place = _unguard(cell(r, placeIdx));
      final amount = Money.round2(row.amount.abs());

      // Already in the app? (same id, or an identical transaction we still have an unmatched copy of)
      final fileId = _unguard(cell(r, idIdx));
      if (fileId.isNotEmpty && existingFpById.containsKey(fileId)) {
        if (matchedExistingIds.add(fileId)) {
          final existingFp = existingFpById[fileId]!;
          final leftForId = existingCounts[existingFp] ?? 0;
          if (leftForId > 0) existingCounts[existingFp] = leftForId - 1;
        }
        duplicates++;
        continue;
      }
      final key = _fingerprint(
        type,
        amount,
        accountId,
        toAccountId,
        row.date,
        title,
      );
      final left = existingCounts[key] ?? 0;
      if (left > 0) {
        existingCounts[key] = left - 1;
        duplicates++;
        continue;
      }

      imported.add(
        TransactionItem(
          id: '', // the provider assigns a fresh UUID
          title: title,
          amount: amount,
          type: type,
          accountId: accountId,
          toAccountId: toAccountId,
          categoryId: categoryId,
          date: row.date,
          notes: _unguard(cell(r, notesIdx)),
          tags: _splitTags(cell(r, tagsIdx)),
          person: person.isEmpty ? null : person,
          place: place.isEmpty ? null : place,
        ),
      );
    }

    return CsvImportResult(
      transactions: imported,
      skipped: skipped,
      defaultedAccount: defaultedAccount,
      defaultedCategory: defaultedCategory,
      duplicates: duplicates,
      defaultedDate: defaultedDate,
      signInferred: signInferred,
      signInferenceUnavailable: needsDefaultType,
      headers: header,
    );
  }

  /// Identity of a transaction for duplicate detection (minute precision, like the CSV).
  static String _fingerprint(
    TransactionType type,
    double amount,
    String accountId,
    String? toAccountId,
    DateTime date,
    String title,
  ) {
    final d = date;
    final stamp =
        '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';
    return '${type.name}|${Money.toMinor(amount)}|$accountId|${toAccountId ?? ''}|$stamp|${title.trim().toLowerCase()}';
  }

  static String _norm(String s) => s
      .replaceAll('\uFEFF', '')
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\s_\-]'), '');

  static List<String> _splitTags(String text) {
    final seen = <String>{};
    return [
      for (final part in text.split(RegExp(r'[;,]')))
        if (part.trim().isNotEmpty && seen.add(_unguard(part.trim())))
          _unguard(part.trim()),
    ];
  }

  static String _clip(String s) =>
      s.length <= 30 ? s : '${s.substring(0, 30)}…';

  static DateTime? _parseDate(String raw, {bool monthFirst = false}) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    final iso = ImportRules.parseIsoDate(s);
    if (iso != null) return iso;

    // 31/12/2026, 12-31-2026, 31.12.2026 [HH:mm[:ss]]
    final m = RegExp(
      r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(s);
    if (m == null) return null;
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2)!);
    final year = int.parse(m.group(3)!);
    var day = monthFirst ? b : a;
    var month = monthFirst ? a : b;
    if (!monthFirst && b > 12 && a <= 12) {
      day = b;
      month = a;
    } else if (monthFirst && a > 12 && b <= 12) {
      day = a;
      month = b;
    }
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    if (year < ImportRules.minYear || year > ImportRules.maxYear) return null;
    final hour = int.tryParse(m.group(4) ?? '') ?? 0;
    final minute = int.tryParse(m.group(5) ?? '') ?? 0;
    final second = int.tryParse(m.group(6) ?? '') ?? 0;
    if (hour > 23 || minute > 59 || second > 59) return null;
    final result = DateTime(year, month, day, hour, minute, second);
    return result.month == month ? result : null; // rejects 31 Feb etc.
  }

  static (int, int)? _parseTime(String raw) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(raw.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    if (h > 23 || min > 59) return null;
    return (h, min);
  }

  // ------------------------------------------------------------- CSV core

  /// RFC 4180 parser: quoted fields, escaped quotes (`""`), embedded newlines,
  /// CRLF/LF/CR line endings, UTF-8 BOM, and `,` / `;` / tab delimiters.
  static List<List<String>> parseCsv(String text, {int? maxRows}) {
    final t = text.startsWith('\uFEFF') ? text.substring(1) : text;
    final delimiter = _detectDelimiter(t);

    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var inQuotes = false;

    void flushRow() {
      if (!(row.length == 1 && row.first.trim().isEmpty)) {
        rows.add(row);
        if (maxRows != null && rows.length > maxRows) {
          final dataLimit = maxRows > 1 ? maxRows - 1 : maxRows;
          throw CsvParseException(
            CsvParseErrorCode.tooManyRows,
            limit: dataLimit,
          );
        }
      }
      row = <String>[];
    }

    for (var i = 0; i < t.length; i++) {
      final c = t[i];
      if (inQuotes) {
        if (c == '"') {
          if (i + 1 < t.length && t[i + 1] == '"') {
            cell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          cell.write(c);
        }
      } else if (c == '"' && cell.toString().trim().isEmpty) {
        cell.clear();
        inQuotes = true;
      } else if (c == delimiter) {
        row.add(cell.toString());
        cell.clear();
      } else if (c == '\r' || c == '\n') {
        if (c == '\r' && i + 1 < t.length && t[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        flushRow();
      } else {
        cell.write(c);
      }
    }
    // An unclosed quote swallows every following row into one cell.
    if (inQuotes) {
      throw const CsvParseException(CsvParseErrorCode.unclosedQuote);
    }
    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      flushRow();
    }
    return rows;
  }

  static String _detectDelimiter(String t) {
    var inQuotes = false;
    final counts = {',': 0, ';': 0, '\t': 0};
    for (var i = 0; i < t.length; i++) {
      final c = t[i];
      if (c == '"') {
        inQuotes = !inQuotes;
      } else if (!inQuotes) {
        if (c == '\n' || c == '\r') break;
        if (counts.containsKey(c)) counts[c] = counts[c]! + 1;
      }
    }
    var best = ',';
    var bestCount = counts[','] ?? 0;
    for (final e in counts.entries) {
      if (e.value > bestCount) {
        best = e.key;
        bestCount = e.value;
      }
    }
    return best;
  }
}

/// One understood CSV row, before account/category resolution.
class _Row {
  const _Row(this.line, this.cells, this.amount, this.date, this.type);

  final int line;
  final List<String> cells;
  final double amount;
  final DateTime date;

  /// `null` = the file did not say (or said something unrecognised).
  final TransactionType? type;
}
