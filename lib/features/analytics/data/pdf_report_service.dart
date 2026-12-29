import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:coinpath/app/state/money_format.dart';
import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/accounts/domain/account.dart';
import 'package:coinpath/features/categories/domain/category.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';
import 'package:coinpath/l10n/domain_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

/// The bundled report fonts. Named rather than listed, so none can go missing
/// or trade places unnoticed. [fallback] is omitted when the report contains
/// only Latin/common characters so the 4 MB CJK font is not loaded or parsed.
typedef _ReportFonts = ({
  TransferableTypedData regular,
  TransferableTypedData bold,
  TransferableTypedData? fallback,
});

/// Plain data handed to the background isolate (closures cannot be sent).
class _PdfRequest {
  const _PdfRequest({
    required this.transactions,
    required this.accounts,
    required this.categories,
    required this.currencySymbol,
    required this.currencyCode,
    required this.startDate,
    required this.endDate,
    required this.languageTag,
    required this.fonts,
  });

  final List<TransactionItem> transactions;
  final List<Account> accounts;
  final List<Category> categories;
  final String currencySymbol;
  final String? currencyCode;
  final DateTime? startDate;
  final DateTime? endDate;
  final String languageTag;
  final _ReportFonts fonts;
}

class PdfReportService {
  /// Rows per table chunk. A MultiPage can only break *between* widgets, so one
  /// giant table per report fails on long ledgers.
  static const int _rowsPerChunk = 25;

  /// A table row cannot break across pages: one taller than a page never
  /// finishes laying out, so cell text is capped.
  static const int _maxCellChars = 300;

  /// Bundled, so exporting works offline and nothing is downloaded. Licences
  /// sit beside them. [_fallbackFont] covers CJK.
  static const String _regularFont = 'assets/fonts/NotoSans-Regular.ttf';
  static const String _boldFont = 'assets/fonts/NotoSans-Bold.ttf';
  static const String _fallbackFont = 'assets/fonts/DroidSansFallbackFull.ttf';

  static ByteData? _cachedRegular;
  static ByteData? _cachedBold;

  static TransferableTypedData _toTransferable(ByteData data) =>
      TransferableTypedData.fromList([
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      ]);

  static bool _needsFallbackFont(
    List<TransactionItem> transactions,
    List<Account> accounts,
    List<Category> categories,
    String currencySymbol,
  ) {
    bool needs(String s) {
      for (final rune in s.runes) {
        if (rune > 0x024F && !_isJoiner(rune)) {
          // Common punctuation/currency symbols are in NotoSans; load the 4 MB
          // CJK fallback for scripts/symbols outside Latin + common punctuation.
          final isCommon = (rune >= 0x2000 && rune <= 0x20CF) || rune == 0x20AC;
          if (!isCommon) return true;
        }
      }
      return false;
    }

    if (needs(currencySymbol)) return true;
    for (final a in accounts) {
      if (needs(a.name)) return true;
    }
    for (final c in categories) {
      if (needs(c.name)) return true;
    }
    for (final t in transactions) {
      if (needs(t.title) ||
          needs(t.notes) ||
          (t.person != null && needs(t.person!)) ||
          (t.place != null && needs(t.place!)) ||
          t.tags.any(needs)) {
        return true;
      }
    }
    return false;
  }

  /// Assets can only be read on the UI isolate.
  static Future<_ReportFonts> _loadFonts({
    required bool includeFallback,
  }) async {
    final regular = _cachedRegular ??= await rootBundle.load(_regularFont);
    final bold = _cachedBold ??= await rootBundle.load(_boldFont);
    final fallback = includeFallback
        ? await rootBundle.load(_fallbackFont)
        : null;
    return (
      regular: _toTransferable(regular),
      bold: _toTransferable(bold),
      fallback: fallback == null ? null : _toTransferable(fallback),
    );
  }

  /// Scripts written right to left or with reordering marks. The pdf package
  /// cannot shape them, and misordered text is worse than a visible "?".
  static bool _needsShaping(int rune) =>
      (rune >= 0x0590 && rune <= 0x08FF) ||
      (rune >= 0x0900 && rune <= 0x0DFF) ||
      (rune >= 0x1000 && rune <= 0x109F) ||
      (rune >= 0x1780 && rune <= 0x17FF) ||
      (rune >= 0xFB1D && rune <= 0xFDFF) ||
      (rune >= 0xFE70 && rune <= 0xFEFC);

  /// Invisible emoji joiners and selectors, dropped rather than shown.
  static bool _isJoiner(int rune) => rune == 0x200D || rune == 0xFE0F;

  /// One line of at most [_maxCellChars] characters that the fonts can draw.
  static String _cellText(String text, bool Function(int) canDraw) {
    final out = StringBuffer();
    var length = 0;
    for (final rune in text.replaceAll(RegExp(r'\s+'), ' ').runes) {
      if (_isJoiner(rune)) continue;
      if (length++ == _maxCellChars) return '$out...';
      out.writeCharCode(canDraw(rune) ? rune : 0x3F);
    }
    return out.toString();
  }

  static Future<Uint8List> generateFinancialReport({
    required List<TransactionItem> transactions,
    required List<Account> accounts,
    required List<Category> categories,
    required String currencySymbol,
    String? currencyCode,
    DateTime? startDate,
    DateTime? endDate,
    Locale? locale,
  }) async {
    final requestedLocale =
        tryMatchSupportedLocale(locale ?? const Locale('en')) ??
        const Locale('en');
    final includeFallback =
        requestedLocale.languageCode == 'zh' ||
        _needsFallbackFont(transactions, accounts, categories, currencySymbol);
    final fonts = await _loadFonts(includeFallback: includeFallback);
    // Building a multi-hundred-page PDF on the UI isolate froze the app.
    return compute(
      _buildReport,
      _PdfRequest(
        transactions: transactions,
        accounts: accounts,
        categories: categories,
        currencySymbol: currencySymbol,
        currencyCode: currencyCode,
        startDate: startDate,
        endDate: endDate,
        languageTag: requestedLocale.toLanguageTag(),
        fonts: fonts,
      ),
    );
  }

  /// A symbol no font has would render as an empty box: use the ISO code.
  static String _pdfSafeSymbol(
    String symbol,
    String? code,
    bool Function(int) canDraw,
  ) {
    if (symbol.runes.every(canDraw)) return symbol;
    return code != null ? '$code ' : '';
  }

  static Future<Uint8List> _buildReport(_PdfRequest r) async {
    final transactions = r.transactions;
    final accounts = r.accounts;
    final categories = r.categories;
    final startDate = r.startDate;
    final endDate = r.endDate;
    final fonts = r.fonts;
    final regularData = fonts.regular.materialize().asByteData();
    final boldData = fonts.bold.materialize().asByteData();
    final fallbackData = fonts.fallback?.materialize().asByteData();

    final regularFont = pw.Font.ttf(regularData);
    final boldFont = pw.Font.ttf(boldData);
    final fallbackFont = fallbackData == null
        ? null
        : pw.Font.ttf(fallbackData);

    final regularGlyphs = TtfParser(regularData).charToGlyphIndexMap;
    final boldGlyphs = TtfParser(boldData).charToGlyphIndexMap;
    final fallbackGlyphs = fallbackData == null
        ? const <int, int>{}
        : TtfParser(fallbackData).charToGlyphIndexMap;
    // Text may print in either weight, and each can only borrow from the
    // fallback, not from the other.
    bool canDraw(int rune) =>
        !_needsShaping(rune) &&
        (fallbackGlyphs.containsKey(rune) ||
            (regularGlyphs.containsKey(rune) && boldGlyphs.containsKey(rune)));
    final currencySymbol = _pdfSafeSymbol(
      r.currencySymbol,
      r.currencyCode,
      canDraw,
    );
    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
        fontFallback: [?fallbackFont],
      ),
    );

    var pdfLocale = tryParseStoredLocale(r.languageTag) ?? const Locale('en');
    final candidateL10n = lookupSafeAppLocalizations(pdfLocale);
    // Fall back to English for scripts that `package:pdf` cannot shape (e.g. Tamil)
    // so headers and dates never degrade into "?" placeholders.
    if (!candidateL10n.pdfAllTimeStatement.runes.every(canDraw)) {
      pdfLocale = const Locale('en');
    }
    final l10n = lookupSafeAppLocalizations(pdfLocale);

    final Map<String, String> accountMap = {
      for (final a in accounts) a.id: localizedAccountName(a, l10n),
    };
    final Map<String, String> categoryMap = {
      for (final c in categories) c.id: localizedCategoryName(c, l10n),
    };

    final filtered = (startDate == null || endDate == null)
        ? transactions
        : transactions.where((tx) {
            final from = DateTime(
              startDate.year,
              startDate.month,
              startDate.day,
            );
            final toExclusive = DateTime(
              endDate.year,
              endDate.month,
              endDate.day + 1,
            );
            return !tx.date.isBefore(from) && tx.date.isBefore(toExclusive);
          }).toList();

    final moneyFmt = MoneyFormat(
      code: r.currencyCode ?? '',
      symbol: currencySymbol,
      locale: pdfLocale.toLanguageTag(),
    );
    double totalIncome = 0;
    double totalExpense = 0;
    for (var tx in filtered) {
      if (tx.type == TransactionType.income) totalIncome += tx.amount;
      if (tx.type == TransactionType.expense) totalExpense += tx.amount;
    }
    totalIncome = Money.roundTo(totalIncome, moneyFmt.decimals);
    totalExpense = Money.roundTo(totalExpense, moneyFmt.decimals);
    final netCashFlow = Money.roundTo(
      totalIncome - totalExpense,
      moneyFmt.decimals,
    );

    final intlTag = intlLocaleTag(pdfLocale.toLanguageTag());
    await initializeDateFormatting(intlTag);
    final dateFormat = DateFormat.yMMMd(intlTag);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        // The default of 20 is too few. A page always holds at least one row.
        maxPages: 100 + filtered.length + accounts.length,
        margin: const pw.EdgeInsets.all(32),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        _cellText(l10n.pdfReportTitle, canDraw),
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('#00897B'),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        (startDate != null && endDate != null)
                            ? _cellText(
                                '${dateFormat.format(startDate)} - ${dateFormat.format(endDate)}',
                                canDraw,
                              )
                            : _cellText(l10n.pdfAllTimeStatement, canDraw),
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    _cellText(
                      l10n.pdfGeneratedOn(dateFormat.format(DateTime.now())),
                      canDraw,
                    ),
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
              pw.Divider(thickness: 1, color: PdfColors.grey300),
              pw.SizedBox(height: 12),
            ],
          );
        },
        build: (pw.Context context) {
          return [
            // Summary Cards
            pw.Row(
              children: [
                pw.Expanded(
                  child: _buildSummaryBox(
                    title: _cellText(l10n.analyticsTotalIncome, canDraw),
                    value: moneyFmt.format(totalIncome, hideInPrivacy: false),
                    color: PdfColor.fromHex('#2E7D32'),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: _buildSummaryBox(
                    title: _cellText(l10n.analyticsTotalExpense, canDraw),
                    value: moneyFmt.format(totalExpense, hideInPrivacy: false),
                    color: PdfColor.fromHex('#C62828'),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: _buildSummaryBox(
                    title: _cellText(l10n.pdfNetSavings, canDraw),
                    value: moneyFmt.format(netCashFlow, hideInPrivacy: false),
                    color: netCashFlow >= 0
                        ? PdfColor.fromHex('#00897B')
                        : PdfColor.fromHex('#C62828'),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Accounts Breakdown
            pw.Text(
              _cellText(l10n.pdfAccountBalances, canDraw),
              style: const pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            for (
              var start = 0;
              start < (accounts.isEmpty ? 1 : accounts.length);
              start += _rowsPerChunk
            )
              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey200,
                  width: 0.5,
                ),
                columnWidths: const {
                  0: pw.FlexColumnWidth(3),
                  1: pw.FlexColumnWidth(2),
                  2: pw.FlexColumnWidth(2),
                },
                children: [
                  if (start == 0)
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey100,
                      ),
                      children: [
                        _tableCell(
                          _cellText(l10n.pdfColAccountName, canDraw),
                          isHeader: true,
                        ),
                        _tableCell(
                          _cellText(l10n.filterType, canDraw),
                          isHeader: true,
                        ),
                        _tableCell(
                          _cellText(l10n.pdfColCurrentBalance, canDraw),
                          isHeader: true,
                          alignRight: true,
                        ),
                      ],
                    ),
                  ...accounts
                      .skip(start)
                      .take(_rowsPerChunk)
                      .map(
                        (acc) => pw.TableRow(
                          children: [
                            _tableCell(
                              _cellText(
                                localizedAccountName(acc, l10n),
                                canDraw,
                              ),
                            ),
                            _tableCell(
                              _cellText(acc.type.localized(l10n), canDraw),
                            ),
                            _tableCell(
                              moneyFmt.format(
                                acc.balance,
                                hideInPrivacy: false,
                              ),
                              alignRight: true,
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            pw.SizedBox(height: 24),

            // Transactions Table
            pw.Text(
              _cellText(l10n.pdfTransactionLedger(filtered.length), canDraw),
              style: const pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            for (var start = 0; start < filtered.length; start += _rowsPerChunk)
              pw.Table(
                border: pw.TableBorder.all(
                  color: PdfColors.grey200,
                  width: 0.5,
                ),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(3),
                  2: const pw.FlexColumnWidth(2.5),
                  3: const pw.FlexColumnWidth(2),
                  4: const pw.FlexColumnWidth(2),
                },
                children: [
                  if (start == 0)
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey100,
                      ),
                      children: [
                        _tableCell(
                          _cellText(l10n.filterDate, canDraw),
                          isHeader: true,
                        ),
                        _tableCell(
                          _cellText(l10n.pdfColDescription, canDraw),
                          isHeader: true,
                        ),
                        _tableCell(
                          _cellText(l10n.txFormCategory, canDraw),
                          isHeader: true,
                        ),
                        _tableCell(
                          _cellText(l10n.txFormAccount, canDraw),
                          isHeader: true,
                        ),
                        _tableCell(
                          _cellText(l10n.fieldAmount, canDraw),
                          isHeader: true,
                          alignRight: true,
                        ),
                      ],
                    ),
                  ...filtered.skip(start).take(_rowsPerChunk).map((tx) {
                    final isExpense = tx.type == TransactionType.expense;
                    final isIncome = tx.type == TransactionType.income;
                    final isTransfer = tx.type == TransactionType.transfer;
                    final prefix = isExpense ? '-' : (isIncome ? '+' : '');
                    final color = isExpense
                        ? PdfColor.fromHex('#C62828')
                        : (isIncome
                              ? PdfColor.fromHex('#2E7D32')
                              : PdfColors.blueGrey800);
                    final fromName =
                        accountMap[tx.accountId] ?? l10n.txTileAccountFallback;
                    final accountLabel = isTransfer
                        ? '$fromName -> ${accountMap[tx.toAccountId] ?? l10n.txTileAccountFallback}'
                        : fromName;
                    final categoryLabel = isTransfer
                        ? l10n.txTypeTransfer
                        : (categoryMap[tx.categoryId] ??
                              l10n.txTileCategoryFallback);
                    return pw.TableRow(
                      children: [
                        _tableCell(
                          _cellText(dateFormat.format(tx.date), canDraw),
                        ),
                        _tableCell(
                          _cellText(
                            localizedTransactionTitle(tx, l10n),
                            canDraw,
                          ),
                        ),
                        _tableCell(_cellText(categoryLabel, canDraw)),
                        _tableCell(_cellText(accountLabel, canDraw)),
                        _tableCell(
                          '$prefix${moneyFmt.format(tx.amount.abs(), hideInPrivacy: false)}',
                          alignRight: true,
                          textColor: color,
                        ),
                      ],
                    );
                  }),
                ],
              ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildSummaryBox({
    required String title,
    required String value,
    required PdfColor color,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey50,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _tableCell(
    String text, {
    bool isHeader = false,
    bool alignRight = false,
    PdfColor textColor = PdfColors.black,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: textColor,
        ),
      ),
    );
  }
}
