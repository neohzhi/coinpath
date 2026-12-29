import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/app/state/app_data.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/app/state/restore_preview.dart';
import 'package:coinpath/data/backup_codec.dart';
import 'package:coinpath/l10n/import_l10n.dart';
import 'package:coinpath/l10n/locale_config.dart';

import '../support/in_memory_ledger_repository.dart';
import '../support/ledger_fixtures.dart';

class _ThrowingReplaceRepo extends InMemoryLedgerRepository {
  @override
  Future<void> replaceAll(BackupData d, {String? undoSnapshot}) async {
    throw StateError('SECRET_INTERNAL_DETAIL');
  }
}

void main() {
  test('every BackupErrorCode, BackupRecordReason, and BackupWarningCode localizes in all 5 locales', () {
    final errors = <BackupFormatException>[
      const BackupFormatException(BackupErrorCode.unexpectedValues),
      const BackupFormatException(BackupErrorCode.invalidJson),
      const BackupFormatException(BackupErrorCode.notJsonObject),
      const BackupFormatException(BackupErrorCode.differentApp),
      const BackupFormatException(BackupErrorCode.invalidVersion),
      const BackupFormatException(
        BackupErrorCode.newerSchema,
        schemaVersion: 2,
      ),
      const BackupFormatException(BackupErrorCode.noCoinpathData),
      const BackupFormatException(
        BackupErrorCode.incompleteBackup,
        missingCollections: ['billSplits', 'templates'],
      ),
      const BackupFormatException(
        BackupErrorCode.collectionNotList,
        collectionKey: 'billSplits',
      ),
      const BackupFormatException(
        BackupErrorCode.tooManyRecords,
        limit: 200000,
      ),
      const BackupFormatException(
        BackupErrorCode.duplicateId,
        collectionKey: 'accounts',
        duplicateId: 'a1',
      ),
      const BackupFormatException(
        BackupErrorCode.invalidRecord,
        collectionKey: 'transactions',
        recordNumber: 2,
        field: 'amount',
        reason: BackupRecordReason.missingOrOutOfRange,
      ),
      const BackupFormatException(
        BackupErrorCode.damagedRecord,
        collectionKey: 'goals',
        recordNumber: 3,
      ),
      const BackupFormatException(
        BackupErrorCode.invalidHeaderField,
        field: 'currency',
      ),
      const BackupFormatException(BackupErrorCode.noAccounts),
      const BackupFormatException(BackupErrorCode.invalidCounts),
      const BackupFormatException(
        BackupErrorCode.countMismatch,
        collectionKey: 'transactions',
        expectedCount: 5,
        actualCount: 4,
      ),
      const BackupFormatException(
        BackupErrorCode.orphanAccountReference,
        count: 1,
      ),
      const BackupFormatException(
        BackupErrorCode.orphanAccountReference,
        count: 3,
      ),
    ];

    final en = lookupSafeAppLocalizations(const Locale('en'));
    for (final locale in kSupportedLocales) {
      final l10n = lookupSafeAppLocalizations(locale);
      for (final err in errors) {
        final text = localizedBackupError(err, l10n);
        expect(text.trim(), isNotEmpty, reason: '$locale $err');
        if (locale.languageCode != 'en') {
          expect(
            text,
            isNot(localizedBackupError(err, en)),
            reason: '$locale $err',
          );
        }
      }
      for (final reason in BackupRecordReason.values) {
        final text = localizedBackupRecordReason(
          reason,
          l10n,
          field: 'amount',
          value: 'bad',
        );
        expect(text.trim(), isNotEmpty, reason: '$locale $reason');
      }
      for (final code in BackupWarningCode.values) {
        final one = localizedBackupWarning(BackupWarning(code, 1), l10n);
        final many = localizedBackupWarning(BackupWarning(code, 5), l10n);
        expect(one.trim(), isNotEmpty, reason: '$locale $code 1');
        expect(many.trim(), isNotEmpty, reason: '$locale $code 5');
        expect(many, contains('5'));
        expect(one, isNot(contains('(s)')));
        expect(many, isNot(contains('(s)')));
        if (locale.languageCode != 'en') {
          expect(
            one,
            isNot(localizedBackupWarning(BackupWarning(code, 1), en)),
          );
        }
      }
    }
  });

  test(
    'applyRestore hides raw StateError details from user-facing error',
    () async {
      final container = ProviderContainer(
        overrides: [
          ledgerRepositoryProvider.overrideWithValue(_ThrowingReplaceRepo()),
          initialAppDataProvider.overrideWithValue(AppData()),
        ],
      );
      addTearDown(container.dispose);

      final parsed = BackupCodec.decode(BackupCodec.encode(sampleData()));
      final preview = RestorePreview(result: parsed, current: const {});
      final err = await container
          .read(appControllerProvider.notifier)
          .applyRestore(preview);
      expect(err, isNotNull);
      expect(err, isNot(contains('SECRET_INTERNAL_DETAIL')));
      expect(
        err,
        lookupSafeAppLocalizations(const Locale('en')).restoreErrInconsistent,
      );
    },
  );
}
