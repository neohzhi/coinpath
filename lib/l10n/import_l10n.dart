import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/data/ledger_repository.dart';
import 'package:coinpath/data/transaction_csv.dart';
import 'package:coinpath/l10n/app_localizations.dart';
import 'package:coinpath/l10n/domain_l10n.dart';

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

/// Translates a typed backup validation failure into the active UI language.
String localizedBackupError(BackupFormatException e, AppLocalizations l10n) {
  String col(String? key) =>
      key == null ? '' : localizedCollectionPluralName(key, l10n);

  return switch (e.code) {
    BackupErrorCode.unexpectedValues => l10n.backupErrUnexpected,
    BackupErrorCode.invalidJson => l10n.backupErrInvalidJson,
    BackupErrorCode.notJsonObject => l10n.backupErrNotJsonObject,
    BackupErrorCode.differentApp => l10n.backupErrDifferentApp,
    BackupErrorCode.invalidVersion => l10n.backupErrInvalidVersion,
    BackupErrorCode.newerSchema => l10n.backupErrNewerSchema(
      e.schemaVersion ?? 0,
    ),
    BackupErrorCode.noCoinpathData => l10n.backupErrNoData,
    BackupErrorCode.incompleteBackup => l10n.backupErrIncomplete(
      e.missingCollections
          .map((k) => localizedCollectionPluralName(k, l10n))
          .join(', '),
    ),
    BackupErrorCode.collectionNotList => l10n.backupErrCollectionNotList(
      col(e.collectionKey),
    ),
    BackupErrorCode.tooManyRecords => l10n.backupErrTooManyRecords(
      e.limit ?? BackupCodec.maxTotalRecords,
    ),
    BackupErrorCode.duplicateId => l10n.backupErrDuplicateId(
      col(e.collectionKey),
      e.duplicateId ?? '',
    ),
    BackupErrorCode.invalidRecord => l10n.backupErrInvalidRecord(
      e.recordNumber ?? 0,
      col(e.collectionKey),
      localizedBackupRecordReason(
        e.reason ?? BackupRecordReason.missingId,
        l10n,
        field: e.field,
        value: e.value,
      ),
    ),
    BackupErrorCode.damagedRecord => l10n.backupErrDamagedRecord(
      e.recordNumber ?? 0,
      col(e.collectionKey),
    ),
    BackupErrorCode.invalidHeaderField => l10n.backupErrInvalidHeaderField(
      e.field ?? '',
    ),
    BackupErrorCode.noAccounts => l10n.backupErrNoAccounts,
    BackupErrorCode.invalidCounts => l10n.backupErrInvalidCounts,
    BackupErrorCode.countMismatch => l10n.backupErrCountMismatch(
      e.expectedCount ?? 0,
      col(e.collectionKey),
      e.actualCount ?? 0,
    ),
    BackupErrorCode.orphanAccountReference => l10n.backupErrOrphanAccount(
      e.count ?? 0,
    ),
  };
}

/// Translates a record-level backup validation reason into the active UI language.
String localizedBackupRecordReason(
  BackupRecordReason reason,
  AppLocalizations l10n, {
  String? field,
  String? value,
}) {
  final f = field ?? '';
  final v = value ?? '';
  return switch (reason) {
    BackupRecordReason.missingId => l10n.backupReasonMissingId,
    BackupRecordReason.nestedTooDeeply => l10n.backupReasonNestedTooDeeply,
    BackupRecordReason.outOfRange => l10n.backupReasonOutOfRange(f),
    BackupRecordReason.tooLong => l10n.backupReasonTooLong(f),
    BackupRecordReason.invalidDate => l10n.backupReasonInvalidDate(f),
    BackupRecordReason.mustBeStringList => l10n.backupReasonMustBeStringList(f),
    BackupRecordReason.missingOrOutOfRange =>
      l10n.backupReasonMissingOrOutOfRange(f),
    BackupRecordReason.mustBeGreaterThanZero =>
      l10n.backupReasonMustBeGreaterThanZero(f),
    BackupRecordReason.unknownType => l10n.backupReasonUnknownType(f, v),
    BackupRecordReason.mustBeText => l10n.backupReasonMustBeText(f),
    BackupRecordReason.categoryNameMissing =>
      l10n.backupReasonCategoryNameMissing,
    BackupRecordReason.transferNeedsDistinctDestination =>
      l10n.backupReasonTransferDestination,
    BackupRecordReason.unknownBudgetPeriod =>
      l10n.backupReasonUnknownBudgetPeriod(v),
    BackupRecordReason.mustBeList => l10n.backupReasonMustBeList(f),
    BackupRecordReason.mustBeObject => l10n.backupReasonMustBeObject(f),
    BackupRecordReason.contributionMissingId =>
      l10n.backupReasonContributionMissingId,
    BackupRecordReason.unknownBillingCycle =>
      l10n.backupReasonUnknownBillingCycle(v),
    BackupRecordReason.billingDayOutOfRange => l10n.backupReasonBillingDayRange,
    BackupRecordReason.billingMonthOutOfRange =>
      l10n.backupReasonBillingMonthRange,
    BackupRecordReason.unknownLoanType => l10n.backupReasonUnknownLoanType(v),
    BackupRecordReason.participantMissingId =>
      l10n.backupReasonParticipantMissingId,
    BackupRecordReason.participantNameMustBeText =>
      l10n.backupReasonParticipantNameText,
    BackupRecordReason.unknownAssetType => l10n.backupReasonUnknownAssetType(v),
    BackupRecordReason.invalidTemplateType =>
      l10n.backupReasonInvalidTemplateType(v),
  };
}

/// Translates a non-fatal backup restore warning using ICU plurals.
String localizedBackupWarning(BackupWarning warning, AppLocalizations l10n) =>
    switch (warning.code) {
      BackupWarningCode.orphanCategoryTransactions =>
        l10n.backupWarnOrphanCategoryTx(warning.count),
      BackupWarningCode.orphanCategoryBudgets =>
        l10n.backupWarnOrphanCategoryBudgets(warning.count),
      BackupWarningCode.invalidSubscriptionReference =>
        l10n.backupWarnInvalidSubRef(warning.count),
      BackupWarningCode.negativeTransactionAmounts =>
        l10n.backupWarnNegativeTxAmount(warning.count),
      BackupWarningCode.oddTransactionDates => l10n.backupWarnOddTxDate(
        warning.count,
      ),
    };

/// Translates a startup unreadable-record warning into the active UI language.
String localizedLoadWarning(LoadWarning warning, AppLocalizations l10n) =>
    l10n.startupUnreadableRecordsSkipped(
      warning.count,
      localizedCollectionPluralName(warning.collectionKey, l10n),
    );
