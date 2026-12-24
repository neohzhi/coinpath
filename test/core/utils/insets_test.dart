import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coinpath/core/utils/insets.dart';

Future<T> _probe<T>(
  WidgetTester tester,
  MediaQueryData data,
  T Function(BuildContext) read,
) async {
  late T result;
  await tester.pumpWidget(
    MediaQuery(
      data: data,
      child: Builder(
        builder: (ctx) {
          result = read(ctx);
          return const SizedBox();
        },
      ),
    ),
  );
  return result;
}

void main() {
  testWidgets('scrollPadding adds the gesture-bar inset', (tester) async {
    final p = await _probe(
      tester,
      const MediaQueryData(
        padding: EdgeInsets.only(bottom: 34),
        viewPadding: EdgeInsets.only(bottom: 34),
      ),
      (c) => c.scrollPadding(),
    );
    expect(p.bottom, 16 + 34);
    expect(p.left, 20);
    expect(p.top, 16);
  });

  testWidgets('scrollPadding adds FAB clearance on top of the inset', (
    tester,
  ) async {
    final p = await _probe(
      tester,
      const MediaQueryData(padding: EdgeInsets.only(bottom: 24)),
      (c) => c.scrollPadding(fab: true),
    );
    expect(p.bottom, 16 + 24 + SystemInsets.fabClearance);
  });

  testWidgets(
    'inside the tabs (inset already consumed) there is no extra padding',
    (tester) async {
      final p = await _probe(
        tester,
        const MediaQueryData(),
        (c) => c.scrollPadding(),
      );
      expect(p.bottom, 16);
    },
  );

  testWidgets(
    'sheet padding uses the gesture bar when the keyboard is closed',
    (tester) async {
      final v = await _probe(
        tester,
        const MediaQueryData(viewPadding: EdgeInsets.only(bottom: 34)),
        (c) => c.sheetBottomPadding(),
      );
      expect(v, 34 + 24);
    },
  );

  testWidgets(
    'sheet padding uses the keyboard when it is taller than the bar',
    (tester) async {
      final v = await _probe(
        tester,
        const MediaQueryData(
          viewPadding: EdgeInsets.only(bottom: 34),
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        (c) => c.sheetBottomPadding(),
      );
      expect(
        v,
        300 + 24,
      ); // not 300 + 34 + 24: the keyboard already covers the bar
    },
  );
}
