import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/data/backup_codec.dart';

import '../support/ledger_fixtures.dart';

BackupFormatException expectRejected(
  String text, {
  BackupErrorCode? code,
  BackupRecordReason? reason,
  String? field,
  String? collectionKey,
}) {
  try {
    BackupCodec.decode(text);
  } on BackupFormatException catch (e) {
    if (code != null) expect(e.code, code);
    if (reason != null) expect(e.reason, reason);
    if (field != null) expect(e.field, field);
    if (collectionKey != null) expect(e.collectionKey, collectionKey);
    return e;
  }
  throw StateError('expected the file to be rejected');
}

void main() {
  group('valid files', () {
    test('round trip keeps everything', () {
      final r = BackupCodec.decode(BackupCodec.encode(sampleData()));
      expect(r.data.counts, equals(sampleData().counts));
      expect(r.version, equals(1));
      expect(r.warnings, isEmpty);
      expect(r.carriedOver, isEmpty);
      expect(r.data.currency, equals('USD'));
    });

    test('a UTF-8 BOM is tolerated', () {
      final r = BackupCodec.decode('\uFEFF${asText(sampleJson())}');
      expect(r.data.accounts, hasLength(2));
    });
  });

  group('files that would silently erase data are refused', () {
    test('file missing a collection', () {
      for (final key in [
        'categories',
        'transactions',
        'budgets',
        'billSplits',
        'templates',
      ]) {
        final j = sampleJson()..remove(key);
        expectRejected(asText(j), code: BackupErrorCode.incompleteBackup);
      }
    });

    test('only an empty accounts list', () {
      expectRejected(
        '{"accounts": []}',
        code: BackupErrorCode.incompleteBackup,
      );
    });

    test('complete file but no accounts', () {
      final j = sampleJson()
        ..['accounts'] = <Object?>[]
        ..['transactions'] = <Object?>[]
        ..['counts'] = {'accounts': 0, 'transactions': 0};
      expectRejected(asText(j), code: BackupErrorCode.noAccounts);
    });

    test('record counts that do not match the content (cut off / edited)', () {
      final j = sampleJson();
      (j['transactions'] as List).removeLast();
      expectRejected(
        asText(j),
        code: BackupErrorCode.countMismatch,
        collectionKey: 'transactions',
      );
    });

    test('non-int record counts and invalid transfers are rejected', () {
      final badCounts = sampleJson();
      (badCounts['counts'] as Map)['accounts'] = '2';
      expectRejected(asText(badCounts), code: BackupErrorCode.invalidCounts);

      final selfTransfer = sampleJson();
      (selfTransfer['transactions'] as List).add({
        'id': 'bad_tr',
        'title': 'Self',
        'amount': 10,
        'type': 'transfer',
        'accountId': 'a1',
        'toAccountId': 'a1',
        'categoryId': 'c1',
        'date': '2026-01-01T00:00:00.000',
      });
      (selfTransfer['counts'] as Map)['transactions'] =
          (selfTransfer['transactions'] as List).length;
      expectRejected(
        asText(selfTransfer),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.transferNeedsDistinctDestination,
      );
    });
  });

  group('malformed or hostile values', () {
    test('wrong-typed schemaVersion / currency never escape as TypeError', () {
      expectRejected(
        asText(sampleJson()..['schemaVersion'] = '1'),
        code: BackupErrorCode.invalidVersion,
      );
      expectRejected(
        asText(sampleJson()..['schemaVersion'] = 1.5),
        code: BackupErrorCode.invalidVersion,
      );
      expectRejected(
        asText(sampleJson()..['schemaVersion'] = 0),
        code: BackupErrorCode.invalidVersion,
      );
      expectRejected(
        asText(sampleJson()..['currency'] = 5),
        code: BackupErrorCode.invalidHeaderField,
        field: 'currency',
      );
      expectRejected(
        asText(sampleJson()..['currency'] = ''),
        code: BackupErrorCode.invalidHeaderField,
        field: 'currency',
      );
      expectRejected(
        asText(sampleJson()..['currencySymbol'] = 'x' * 40),
        code: BackupErrorCode.invalidHeaderField,
        field: 'currencySymbol',
      );
    });

    test('newer schema, other app, not json, not an object', () {
      expectRejected(
        asText(sampleJson()..['schemaVersion'] = 2),
        code: BackupErrorCode.newerSchema,
      );
      expectRejected(
        asText(sampleJson()..['app'] = 'moneyz'),
        code: BackupErrorCode.differentApp,
      );
      expectRejected('not json at all', code: BackupErrorCode.invalidJson);
      expectRejected('[]', code: BackupErrorCode.notJsonObject);
      expectRejected('{}', code: BackupErrorCode.noCoinpathData);
    });

    test(
      'duplicate ids are refused (no silent overwrite, no database crash)',
      () {
        var j = sampleJson();
        (j['accounts'] as List).add(
          Map<String, dynamic>.from((j['accounts'] as List).first as Map),
        );
        j['counts'] = {...(j['counts'] as Map), 'accounts': 3};
        expectRejected(
          asText(j),
          code: BackupErrorCode.duplicateId,
          collectionKey: 'accounts',
        );
        j = sampleJson();
        (j['transactions'] as List).add(
          Map<String, dynamic>.from((j['transactions'] as List).first as Map),
        );
        j['counts'] = {...(j['counts'] as Map), 'transactions': 3};
        expectRejected(
          asText(j),
          code: BackupErrorCode.duplicateId,
          collectionKey: 'transactions',
        );
      },
    );

    test('impossible values: unknown types, huge or non-numeric amounts and balances', () {
      Map<String, dynamic> withTx(String k, Object v) {
        final j = sampleJson();
        ((j['transactions'] as List).first as Map)[k] = v;
        return j;
      }

      expectRejected(
        asText(withTx('type', 'bogus')),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.unknownType,
      );
      expectRejected(
        asText(withTx('amount', 1e300)),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.outOfRange,
      );
      expectRejected(
        asText(withTx('amount', 'ten')),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.missingOrOutOfRange,
      );
      final j = sampleJson();
      ((j['accounts'] as List).first as Map)['balance'] = 1e15;
      expectRejected(
        asText(j),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.outOfRange,
      );
      final k = sampleJson();
      ((k['accounts'] as List).first as Map)['type'] = 'crypto';
      expectRejected(
        asText(k),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.unknownType,
      );
    });

    test('a transaction pointing at a missing account is refused', () {
      final j = sampleJson();
      ((j['transactions'] as List).first as Map)['accountId'] = 'ghost';
      expectRejected(asText(j), code: BackupErrorCode.orphanAccountReference);
    });

    test('suspicious but possible data only warns', () {
      final j = sampleJson();
      ((j['transactions'] as List).first as Map)['date'] =
          '1970-01-01T00:00:00.000';
      final r = BackupCodec.decode(asText(j));
      expect(r.warnings.length, equals(1));
      expect(r.warnings, [
        const BackupWarning(BackupWarningCode.oddTransactionDates, 1),
      ]);
    });

    test('zero or negative transaction amounts are rejected externally but allowed when trusted', () {
      for (final badAmount in [0, -5]) {
        final j = sampleJson();
        ((j['transactions'] as List).first as Map)['amount'] = badAmount;
        expectRejected(
          asText(j),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.mustBeGreaterThanZero,
        );
        final trusted = BackupCodec.decode(asText(j), trusted: true);
        expect(trusted.data.transactions.first.amount, equals(badAmount));
        if (badAmount < 0) {
          expect(trusted.warnings, [
            const BackupWarning(
              BackupWarningCode.negativeTransactionAmounts,
              1,
            ),
          ]);
        }
      }
    });

    test('excessive nesting depth is rejected', () {
      Object nested = 'leaf';
      for (var i = 0; i <= BackupCodec.maxNestingDepth + 2; i++) {
        nested = {'n': nested};
      }
      final j = sampleJson();
      ((j['accounts'] as List).first as Map)['extra'] = nested;
      expectRejected(
        asText(j),
        code: BackupErrorCode.invalidRecord,
        reason: BackupRecordReason.nestedTooDeeply,
      );
    });

    test('total record count cap rejects oversized external backups', () {
      final j = sampleJson();
      final accounts = j['accounts'] as List;
      final tmpl = {
        'id': 'tmpl',
        'name': 'Coffee',
        'title': 'Coffee',
        'amount': 5,
        'type': 'expense',
        'accountId': (accounts.first as Map)['id'],
        'categoryId': 'c1',
      };
      j['templates'] = List.generate(
        BackupCodec.maxTotalRecords,
        (i) => {...tmpl, 'id': 't_$i'},
      );
      j['counts'] = {
        ...(j['counts'] as Map),
        'templates': BackupCodec.maxTotalRecords,
      };
      expectRejected(asText(j), code: BackupErrorCode.tooManyRecords);
    });

    test(
      'strict validators reject invalid records in remaining collections',
      () {
        Map<String, dynamic> withRecord(String key, Map<String, dynamic> rec) {
          final j = sampleJson();
          j[key] = [rec];
          j['counts'] = {...(j['counts'] as Map), key: 1};
          return j;
        }

        // Account non-string name
        final badAcc = sampleJson();
        ((badAcc['accounts'] as List).first as Map)['name'] = 123;
        expectRejected(
          asText(badAcc),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.mustBeText,
          field: 'name',
        );

        // Category empty name
        final badCat = sampleJson();
        ((badCat['categories'] as List).first as Map)['name'] = '   ';
        expectRejected(
          asText(badCat),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.categoryNameMissing,
        );

        // Transaction tags must be list of strings
        final badTags = sampleJson();
        ((badTags['transactions'] as List).first as Map)['tags'] = ['ok', 42];
        expectRejected(
          asText(badTags),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.mustBeStringList,
        );

        // Budget invalid period & non-positive limit
        expectRejected(
          asText(
            withRecord('budgets', {
              'id': 'b1',
              'name': 'Food',
              'limitAmount': 0,
              'period': 'monthly',
              'categoryIds': ['c1'],
              'createdAt': '2026-01-01T00:00:00.000',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.missingOrOutOfRange,
          field: 'limitAmount',
        );
        expectRejected(
          asText(
            withRecord('budgets', {
              'id': 'b1',
              'name': 'Food',
              'limitAmount': 100,
              'period': 'decade',
              'categoryIds': ['c1'],
              'createdAt': '2026-01-01T00:00:00.000',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.unknownBudgetPeriod,
        );

        // Goal bad contribution & negative currentAmount
        expectRejected(
          asText(
            withRecord('goals', {
              'id': 'g1',
              'name': 'Trip',
              'targetAmount': 500,
              'currentAmount': -1,
              'targetDate': '2027-01-01T00:00:00.000',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.missingOrOutOfRange,
          field: 'currentAmount',
        );
        expectRejected(
          asText(
            withRecord('goals', {
              'id': 'g1',
              'name': 'Trip',
              'targetAmount': 500,
              'currentAmount': 10,
              'targetDate': '2027-01-01T00:00:00.000',
              'contributions': [
                {'id': '', 'amount': 10, 'date': '2026-01-01T00:00:00.000'},
              ],
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.contributionMissingId,
        );

        // Subscription invalid cycle, billingDay, billingMonth
        expectRejected(
          asText(
            withRecord('subscriptions', {
              'id': 's1',
              'name': 'Sub',
              'amount': 10,
              'cycle': 'weekly',
              'billingDay': 5,
              'categoryId': 'c1',
              'accountId': 'a1',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.unknownBillingCycle,
        );
        expectRejected(
          asText(
            withRecord('subscriptions', {
              'id': 's1',
              'name': 'Sub',
              'amount': 10,
              'cycle': 'monthly',
              'billingDay': 32,
              'categoryId': 'c1',
              'accountId': 'a1',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.billingDayOutOfRange,
        );
        expectRejected(
          asText(
            withRecord('subscriptions', {
              'id': 's1',
              'name': 'Sub',
              'amount': 10,
              'cycle': 'yearly',
              'billingDay': 10,
              'billingMonth': 13,
              'categoryId': 'c1',
              'accountId': 'a1',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.billingMonthOutOfRange,
        );

        // Loan invalid type & payment amount <= 0
        expectRejected(
          asText(
            withRecord('loans', {
              'id': 'l1',
              'contactName': 'Sam',
              'amount': 100,
              'remainingAmount': 50,
              'type': 'gift',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.unknownLoanType,
        );
        expectRejected(
          asText(
            withRecord('loans', {
              'id': 'l1',
              'contactName': 'Sam',
              'amount': 100,
              'remainingAmount': 50,
              'type': 'lent',
              'payments': [
                {'id': 'p1', 'amount': 0, 'date': '2026-01-01T00:00:00.000'},
              ],
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.missingOrOutOfRange,
          field: 'payment.amount',
        );

        // BillSplit invalid participant owed
        expectRejected(
          asText(
            withRecord('billSplits', {
              'id': 'bs1',
              'title': 'Dinner',
              'totalAmount': 50,
              'createdAt': '2026-01-01T00:00:00.000',
              'participants': [
                {'id': 'p1', 'name': 'Alex', 'amountOwed': -5},
              ],
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.missingOrOutOfRange,
          field: 'participant.amountOwed',
        );

        // Asset unknown type & negative value
        expectRejected(
          asText(
            withRecord('assets', {
              'id': 'as1',
              'name': 'Ring',
              'value': 100,
              'type': 'nft',
              'updatedAt': '2026-01-01T00:00:00.000',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.unknownAssetType,
        );
        expectRejected(
          asText(
            withRecord('assets', {
              'id': 'as1',
              'name': 'Ring',
              'value': -10,
              'type': 'gold',
              'updatedAt': '2026-01-01T00:00:00.000',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.missingOrOutOfRange,
          field: 'value',
        );

        // Template transfer type & non-positive amount
        expectRejected(
          asText(
            withRecord('templates', {
              'id': 'tp1',
              'name': 'Move',
              'title': 'Move',
              'amount': 20,
              'type': 'transfer',
              'accountId': 'a1',
              'categoryId': 'c1',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.invalidTemplateType,
        );
        expectRejected(
          asText(
            withRecord('templates', {
              'id': 'tp1',
              'name': 'Coffee',
              'title': 'Coffee',
              'amount': 0,
              'type': 'expense',
              'accountId': 'a1',
              'categoryId': 'c1',
            }),
          ),
          code: BackupErrorCode.invalidRecord,
          reason: BackupRecordReason.missingOrOutOfRange,
          field: 'amount',
        );
      },
    );

    test('counts that are not a map are refused', () {
      expectRejected(
        asText(sampleJson()..['counts'] = 5),
        code: BackupErrorCode.invalidCounts,
      );
    });
  });

  group('fuzzing: nothing but FormatException can escape', () {
    final weird = <Object?>[
      null,
      5,
      -1,
      1.5,
      'x',
      '',
      true,
      <Object?>[],
      <String, Object?>{},
      [1, 2],
      1e300,
    ];

    void mustNotCrash(String text, String what) {
      try {
        BackupCodec.decode(text);
      } on FormatException {
        // fine
      } catch (e) {
        throw StateError('$what escaped as ${e.runtimeType}: $e');
      }
    }

    test('every top-level field replaced by odd values', () {
      for (final key in sampleJson().keys) {
        for (final w in weird) {
          mustNotCrash(
            asText(sampleJson()..[key] = w),
            'top-level "$key" = $w',
          );
        }
      }
    });

    test(
      'every field of the first record of every list replaced by odd values',
      () {
        final base = sampleJson();
        for (final key in base.keys) {
          final v = base[key];
          if (v is! List || v.isEmpty || v.first is! Map) continue;
          for (final field in (v.first as Map).keys) {
            for (final w in weird) {
              final j = sampleJson();
              ((j[key] as List).first as Map)[field] = w;
              mustNotCrash(asText(j), '$key[0].$field = $w');
            }
          }
        }
      },
    );

    test('a record that is not an object', () {
      for (final w in weird) {
        final j = sampleJson();
        (j['accounts'] as List)[0] = w;
        mustNotCrash(asText(j), 'accounts[0] = $w');
      }
    });

    test(
      'truncating a valid file anywhere never yields a successful import',
      () {
        final text = BackupCodec.encode(sampleData());
        for (var cut = 0; cut < text.length - 1; cut += 7) {
          try {
            BackupCodec.decode(text.substring(0, cut));
          } on FormatException {
            continue;
          }
          throw StateError(
            'truncated file (cut at $cut of ${text.length}) was accepted',
          );
        }
      },
    );
  });

  test('encode is valid JSON with the manifest', () {
    final j = jsonDecode(BackupCodec.encode(sampleData())) as Map;
    expect((j['counts'] as Map)['transactions'], equals(2));
  });
}
