import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/l10n/app_localizations.dart';

/// Translates a typed CSV import refusal or skipped-row issue into the active
/// UI language.
String localizedCsvIssue(CsvSkipIssue issue, AppLocalizations l10n) {
  final row = issue.row ?? 0;
  return switch (issue.code) {
    CsvIssueCode.notTextCsv => l10n.csvErrNotTextCsv,
    CsvIssueCode.unclosedQuote => l10n.csvErrUnclosedQuote,
    CsvIssueCode.tooManyRows =>
      issue.rowCount != null
          ? l10n.csvErrTooManyRows(issue.rowCount!, issue.limit ?? 0)
          : l10n.csvErrTooManyRowsOverLimit(issue.limit ?? 0),
    CsvIssueCode.missingRequiredColumn => l10n.csvErrMissingRequiredColumn(
      issue.column ?? '',
    ),
    CsvIssueCode.noAccounts => l10n.csvErrNoAccounts,
    CsvIssueCode.extraValues => l10n.csvErrRowExtraValues(row),
    CsvIssueCode.textTooLongOrTooManyTags => l10n.csvErrRowTextTooLongOrTags(
      row,
    ),
    CsvIssueCode.invalidAmount => l10n.csvErrRowInvalidAmount(row),
    CsvIssueCode.amountTooLarge => l10n.csvErrRowAmountTooLarge(row),
    CsvIssueCode.invalidDate => l10n.csvErrRowInvalidDate(
      row,
      issue.value ?? '',
    ),
    CsvIssueCode.invalidTransferDestination => l10n.csvErrRowInvalidTransfer(
      row,
    ),
  };
}
