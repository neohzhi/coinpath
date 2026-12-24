import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/features/transactions/domain/transaction_filter.dart';
import 'package:coinpath/features/transactions/domain/transaction_item.dart';

// Wednesday 11 Nov 2026 (the week runs Mon 9 - Sun 15).
final now = DateTime(2026, 11, 11, 15, 30);

TransactionItem t(
  String id,
  double amount,
  DateTime date, {
  TransactionType type = TransactionType.expense,
  String account = 'cash',
  String? to,
  String category = 'food',
  List<String> tags = const [],
  String? person,
  String? place,
  bool recurring = false,
  bool attachment = false,
  String? title,
  String notes = '',
}) => TransactionItem(
  id: id,
  title: title ?? id,
  amount: amount,
  type: type,
  accountId: account,
  toAccountId: to,
  categoryId: category,
  date: date,
  tags: tags,
  person: person,
  place: place,
  isRecurring: recurring,
  hasAttachment: attachment,
  notes: notes,
);

List<String> ids(
  TransactionFilter f,
  List<TransactionItem> all, {
  DateTime? at,
}) => f.apply(all, now: at ?? now).map((e) => e.id).toList();

void main() {
  group('defaults', () {
    test('an empty filter matches everything and counts nothing', () {
      const f = TransactionFilter();
      expect(f.activeCount, 0);
      expect(f.isFiltering, isFalse);
      expect(
        ids(f, [t('a', 1, DateTime(2020)), t('b', 2, DateTime(2030))]).length,
        2,
      );
    });
  });

  group('groups: OR inside a group, AND between groups', () {
    final all = [
      t(
        'food-cash',
        10,
        DateTime(2026, 11, 2),
        category: 'food',
        account: 'cash',
      ),
      t(
        'trans-cash',
        20,
        DateTime(2026, 11, 3),
        category: 'transport',
        account: 'cash',
      ),
      t(
        'food-bank',
        30,
        DateTime(2026, 11, 4),
        category: 'food',
        account: 'bank',
      ),
      t(
        'pay',
        40,
        DateTime(2026, 11, 5),
        type: TransactionType.income,
        category: 'salary',
        account: 'bank',
      ),
    ];
    test('several categories = either', () {
      expect(
        ids(
          const TransactionFilter(categoryIds: {'food', 'transport'}),
          all,
        ).toSet(),
        {'food-cash', 'trans-cash', 'food-bank'},
      );
    });
    test('categories AND account', () {
      expect(
        ids(
          const TransactionFilter(categoryIds: {'food'}, accountIds: {'bank'}),
          all,
        ),
        ['food-bank'],
      );
    });
    test('types', () {
      expect(
        ids(const TransactionFilter(types: {TransactionType.income}), all),
        ['pay'],
      );
      expect(
        ids(
          const TransactionFilter(
            types: {TransactionType.income, TransactionType.expense},
          ),
          all,
        ).length,
        4,
      );
    });
    test('an account filter matches either side of a transfer', () {
      final tr = t(
        'move',
        5,
        DateTime(2026, 11, 6),
        type: TransactionType.transfer,
        account: 'cash',
        to: 'savings',
      );
      expect(ids(const TransactionFilter(accountIds: {'savings'}), [tr]), [
        'move',
      ]);
      expect(ids(const TransactionFilter(accountIds: {'cash'}), [tr]), [
        'move',
      ]);
      expect(ids(const TransactionFilter(accountIds: {'bank'}), [tr]), isEmpty);
    });
  });

  group('labels, people, places, flags', () {
    final all = [
      t(
        'a',
        1,
        DateTime(2026, 11, 1),
        tags: ['trip', 'work'],
        person: 'Alex',
        place: 'Cafe',
      ),
      t(
        'b',
        2,
        DateTime(2026, 11, 2),
        tags: ['trip'],
        person: ' Sam ',
        place: 'Mall',
        recurring: true,
      ),
      t('c', 3, DateTime(2026, 11, 3), attachment: true),
    ];
    test('tags: any of', () {
      expect(
        ids(const TransactionFilter(tags: {'work', 'trip'}), all).toSet(),
        {'a', 'b'},
      );
      expect(ids(const TransactionFilter(tags: {'work'}), all), ['a']);
    });
    test('people and places are exact (people trimmed)', () {
      expect(ids(const TransactionFilter(people: {'Sam'}), all), ['b']);
      expect(ids(const TransactionFilter(places: {'Cafe'}), all), ['a']);
      expect(ids(const TransactionFilter(people: {'Al'}), all), isEmpty);
    });
    test('recurring / attachment', () {
      expect(ids(const TransactionFilter(recurringOnly: true), all), ['b']);
      expect(ids(const TransactionFilter(attachmentOnly: true), all), ['c']);
    });
  });

  group('date presets', () {
    DateTime d(int m, int day, [int h = 12]) => DateTime(2026, m, day, h);
    final all = [
      t('sun-prev', 1, d(11, 8, 23)), // Sunday before this week
      t('mon', 1, d(11, 9, 0)), // Monday 00:00
      t('wed', 1, d(11, 11)),
      t('sun', 1, DateTime(2026, 11, 15, 23, 59)),
      t('mon-next', 1, d(11, 16, 0)),
      t('nov1', 1, d(11, 1, 0)),
      t('nov30', 1, DateTime(2026, 11, 30, 23, 59)),
      t('dec1', 1, d(12, 1, 0)),
      t('oct31', 1, DateTime(2026, 10, 31, 23, 59)),
      t('oct1', 1, d(10, 1, 0)),
      t('sep1', 1, d(9, 1, 0)),
      t('aug31', 1, DateTime(2026, 8, 31, 23, 59)),
      t('jan1', 1, d(1, 1, 0)),
      t('dec31-prev', 1, DateTime(2025, 12, 31, 23, 59)),
    ];
    Set<String> run(DatePreset p) =>
        ids(TransactionFilter(datePreset: p), all).toSet();

    test('today', () => expect(run(DatePreset.today), {'wed'}));
    test('this week starts on Monday and ends Sunday night', () {
      expect(run(DatePreset.thisWeek), {'mon', 'wed', 'sun'});
    });
    test('this month is the whole calendar month (later days included)', () {
      expect(run(DatePreset.thisMonth), {
        'nov1',
        'mon',
        'sun-prev',
        'wed',
        'sun',
        'mon-next',
        'nov30',
      });
    });
    test(
      'last month',
      () => expect(run(DatePreset.lastMonth), {'oct1', 'oct31'}),
    );
    test('last 3 months = Sep 1 through the end of this month', () {
      expect(
        run(DatePreset.last3Months)
            .containsAll({'sep1', 'oct1', 'oct31', 'nov1', 'nov30'}),
        isTrue,
      );
      expect(run(DatePreset.last3Months).contains('aug31'), isFalse);
      expect(run(DatePreset.last3Months).contains('dec1'), isFalse);
    });
    test('this year', () {
      expect(run(DatePreset.thisYear).contains('jan1'), isTrue);
      expect(run(DatePreset.thisYear).contains('dec31-prev'), isFalse);
      expect(run(DatePreset.thisYear).contains('dec1'), isTrue);
    });

    test(
      'year boundary: in January, last month is December of the previous year',
      () {
        final jan = DateTime(2027, 1, 5);
        const f = TransactionFilter(datePreset: DatePreset.lastMonth);
        final r = f.dateRange(jan)!;
        expect(r.start, DateTime(2026, 12, 1));
        expect(r.endExclusive, DateTime(2027, 1, 1));
        expect(
          const TransactionFilter(datePreset: DatePreset.last3Months)
              .dateRange(jan)!
              .start,
          DateTime(2026, 11, 1),
        );
      },
    );

    test(
      'custom range includes the whole end day and tolerates swapped dates',
      () {
        final f = TransactionFilter(
          datePreset: DatePreset.custom,
          customStart: DateTime(2026, 11, 9),
          customEnd: DateTime(2026, 11, 11),
        );
        expect(ids(f, all).toSet(), {'mon', 'wed'});
        final swapped = TransactionFilter(
          datePreset: DatePreset.custom,
          customStart: DateTime(2026, 11, 11),
          customEnd: DateTime(2026, 11, 9),
        );
        expect(ids(swapped, all).toSet(), {'mon', 'wed'});
      },
    );

    test(
      'a custom preset with no dates restricts nothing and is not counted',
      () {
        const f = TransactionFilter(datePreset: DatePreset.custom);
        expect(f.activeCount, 0);
        expect(ids(f, all).length, all.length);
      },
    );
  });

  group('amount', () {
    final all = [
      t('a', 10, DateTime(2026, 11, 1)),
      t('b', 50, DateTime(2026, 11, 2)),
      t('c', 0.3, DateTime(2026, 11, 3)),
      t('d', 100, DateTime(2026, 11, 4)),
    ];
    test('bounds are inclusive', () {
      expect(
        ids(
          const TransactionFilter(minAmount: 50, maxAmount: 100),
          all,
        ).toSet(),
        {'b', 'd'},
      );
      expect(ids(const TransactionFilter(minAmount: 10), all).toSet(), {
        'a',
        'b',
        'd',
      });
      expect(ids(const TransactionFilter(maxAmount: 10), all).toSet(), {
        'a',
        'c',
      });
    });
    test('compared in cents, so float noise cannot exclude an exact match (0.1 + 0.2)', () {
      expect(
        ids(const TransactionFilter(maxAmount: 0.1 + 0.2), all).contains('c'),
        isTrue,
      );
    });
  });

  group('search text', () {
    final all = [
      t('1', 1, DateTime(2026, 11, 1), title: 'Starbucks latte'),
      t('2', 1, DateTime(2026, 11, 2), notes: 'birthday gift'),
      t('3', 1, DateTime(2026, 11, 3), person: 'Alex'),
      t('4', 1, DateTime(2026, 11, 4), place: 'Airport'),
      t('5', 1, DateTime(2026, 11, 5), tags: ['holiday']),
      t('6', 1, DateTime(2026, 11, 6), category: 'groceries'),
      t('7', 1, DateTime(2026, 11, 7), account: 'visa'),
    ];
    List<String> q(String s) => ids(TransactionFilter(query: s), all);
    test('title, notes, person, place and tag', () {
      expect(q('latte'), ['1']);
      expect(q('BIRTHDAY'), ['2']);
      expect(q('  alex '), ['3']);
      expect(q('air'), ['4']);
      expect(q('holi'), ['5']);
    });
    test('category and account names when provided', () {
      const f = TransactionFilter(query: 'grocer');
      expect(
        f
            .apply(all, now: now, categoryNames: {'groceries': 'Groceries'})
            .map((e) => e.id),
        ['6'],
      );
      expect(
        const TransactionFilter(query: 'visa')
            .apply(all, now: now, accountNames: {'visa': 'Visa Card'})
            .map((e) => e.id),
        ['7'],
      );
    });
  });

  group('sorting', () {
    final all = [
      t('mid', 20, DateTime(2026, 11, 5)),
      t('old-big', 90, DateTime(2026, 11, 1)),
      t('new-small', 5, DateTime(2026, 11, 9)),
      t('tie-new', 20, DateTime(2026, 11, 8)),
    ];
    test('newest / oldest', () {
      expect(ids(const TransactionFilter(), all), [
        'new-small',
        'tie-new',
        'mid',
        'old-big',
      ]);
      expect(ids(const TransactionFilter(sort: TransactionSort.oldest), all), [
        'old-big',
        'mid',
        'tie-new',
        'new-small',
      ]);
    });
    test('highest / lowest, equal amounts fall back to newest first', () {
      expect(ids(const TransactionFilter(sort: TransactionSort.highest), all), [
        'old-big',
        'tie-new',
        'mid',
        'new-small',
      ]);
      expect(ids(const TransactionFilter(sort: TransactionSort.lowest), all), [
        'new-small',
        'tie-new',
        'mid',
        'old-big',
      ]);
    });
  });

  group('state helpers', () {
    test(
      'activeCount counts groups, not values, and ignores search and sort',
      () {
        const f = TransactionFilter(
          query: 'x',
          sort: TransactionSort.lowest,
          categoryIds: {'a', 'b', 'c'},
          types: {TransactionType.expense},
          datePreset: DatePreset.thisMonth,
          minAmount: 1,
          maxAmount: 5,
          recurringOnly: true,
        );
        expect(f.activeCount, 5); // categories, types, date, amount, recurring
      },
    );

    test('cleared keeps search and sort; reset keeps only the search', () {
      const f = TransactionFilter(
        query: 'q',
        sort: TransactionSort.oldest,
        tags: {'a'},
        minAmount: 2,
      );
      expect(f.cleared().activeCount, 0);
      expect(f.cleared().query, 'q');
      expect(f.cleared().sort, TransactionSort.oldest);
      expect(f.reset.sort, TransactionSort.newest);
      expect(f.reset.query, 'q');
    });

    test('count equals the length of apply()', () {
      final all = [
        for (var i = 0; i < 30; i++)
          t(
            't$i',
            i + 1.0,
            DateTime(2026, 11, 1 + i % 28),
            category: i.isEven ? 'a' : 'b',
          ),
      ];
      const f = TransactionFilter(categoryIds: {'a'}, minAmount: 5);
      expect(f.count(all, now: now), f.apply(all, now: now).length);
    });

    test('equality ignores set ordering', () {
      expect(
        const TransactionFilter(tags: {'a', 'b'}) ==
            const TransactionFilter(tags: {'b', 'a'}),
        isTrue,
      );
      expect(
        const TransactionFilter(tags: {'a'}) ==
            const TransactionFilter(tags: {'b'}),
        isFalse,
      );
      expect(
        const TransactionFilter(tags: {'a', 'b'}).hashCode,
        const TransactionFilter(tags: {'b', 'a'}).hashCode,
      );
    });

    test('clearing one amount bound keeps the other', () {
      final f = const TransactionFilter(
        minAmount: 1,
        maxAmount: 9,
      ).copyWith(clearMinAmount: true);
      expect(f.minAmount, isNull);
      expect(f.maxAmount, 9.0);
    });
  });

  group('describe (removable chips)', () {
    test('one chip per active group, with readable labels', () {
      const f = TransactionFilter(
        types: {TransactionType.expense, TransactionType.income},
        categoryIds: {'b', 'a'},
        accountIds: {'cash'},
        tags: {'trip'},
        people: {'Alex'},
        datePreset: DatePreset.thisMonth,
        minAmount: 50,
        recurringOnly: true,
        sort: TransactionSort.highest,
      );
      final labels = f
          .describe(
            categoryNames: const {'a': 'Food', 'b': 'Fuel'},
            accountNames: const {'cash': 'Cash'},
            formatAmount: (v) => '\$${v.toStringAsFixed(0)}',
          )
          .map((c) => c.label)
          .toList();
      expect(labels, [
        'Expense, Income',
        'This month',
        '≥ \$50',
        'Cash',
        'Food +1',
        '#trip',
        '@Alex',
        'Recurring',
        'Highest amount',
      ]);
    });

    test('removing a chip removes exactly that criterion', () {
      const f = TransactionFilter(
        categoryIds: {'a'},
        tags: {'t'},
        minAmount: 5,
        datePreset: DatePreset.today,
      );
      for (final chip in f.describe()) {
        expect(chip.removed.activeCount, f.activeCount - 1, reason: chip.label);
      }
      final withoutTag = f
          .describe()
          .firstWhere((c) => c.label == '#t')
          .removed;
      expect(withoutTag.categoryIds, {'a'});
      expect(withoutTag.tags, isEmpty);
    });

    test('custom range label uses the supplied formatter and shows the inclusive end day', () {
      final f = TransactionFilter(
        datePreset: DatePreset.custom,
        customStart: DateTime(2026, 11, 3),
        customEnd: DateTime(2026, 11, 9),
      );
      expect(
        f.describe(formatDay: (d) => '${d.day}/${d.month}').single.label,
        '3/11 – 9/11',
      );
    });

    test('an untouched filter has no chips', () {
      expect(const TransactionFilter().describe(), isEmpty);
    });

    test('text search matches transfer destination account name', () {
      final transfer = t(
        'tr1',
        50,
        DateTime(2026, 11, 5),
        type: TransactionType.transfer,
        account: 'cash',
        to: 'savings',
      );
      final matches = const TransactionFilter(query: 'savings').apply(
        [transfer],
        now: now,
        accountNames: {'cash': 'Cash Wallet', 'savings': 'Savings Vault'},
      );
      expect(matches.map((e) => e.id), ['tr1']);
    });
  });
}
