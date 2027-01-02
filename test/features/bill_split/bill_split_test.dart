import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/utils/money.dart';
import 'package:coinpath/features/bill_split/domain/bill_split.dart';

void main() {
  group('BillSplit', () {
    test('uneven split sums exactly and can be fully collected', () {
      final shares = Money.splitEvenly(100, 3);
      final split = BillSplit(
        id: 'b',
        title: 'Dinner',
        totalAmount: 100,
        createdAt: DateTime(2026, 1, 1),
        participants: [
          for (var i = 0; i < 3; i++)
            BillParticipant(
              id: '$i',
              name: 'p$i',
              amountOwed: shares[i],
              hasPaid: true,
            ),
        ],
      );
      expect(split.totalCollected, 100.0);
      expect(
        split.totalCollected,
        split.totalAmount,
      ); // nothing left to collect
    });
  });
}
