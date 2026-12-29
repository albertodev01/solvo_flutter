import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<ResultTable> pumpTable(
    WidgetTester tester, {
    required Size window,
    int size = 2,
    bool scrollable = false,
  }) async {
    tester.setWindowSize(window);
    await tester.pumpWidget(
      TestMaterialApp(
        child: StepTable(
          steps: [
            IterationStep(values: List.filled(size, const Complex.zero())),
            IterationStep(
              values: List.filled(size, const Complex.fromReal(1 / 3)),
              change: 1 / 3,
            ),
          ],
          scrollable: scrollable,
        ),
      ),
    );

    return tester.widget(find.byType(ResultTable));
  }

  group('StepTable', () {
    testWidgets('has a column for each unknown and one for the change', (
      tester,
    ) async {
      final table = await pumpTable(tester, window: desktopSize);

      expect(table.headers, [
        'n',
        'x₁',
        'x₂',
        tester.l10n.systemChangeHeader,
      ]);
      expect(table.columnFlexes, hasLength(table.headers.length));
      expect(
        table.rows.map((row) => row.map((cell) => cell.text)),
        [
          ['0', '0', '0', '—'],
          ['1', '0.333333', '0.333333', '0.33'],
        ],
      );
    });

    testWidgets('makes the last step stand out', (tester) async {
      final table = await pumpTable(tester, window: desktopSize);

      expect(
        table.rows.map((row) => row.every((cell) => cell.emphasized)),
        [false, true],
      );
    });

    testWidgets('has fewer digits when there is less space', (tester) async {
      for (final (window, size, text, dense) in const [
        (desktopSize, 3, '0.333333', false),
        (desktopSize, 4, '0.33333', true),
        (phoneSize, 3, '0.33333', true),
        (phoneSize, 5, '0.333', true),
      ]) {
        final table = await pumpTable(tester, window: window, size: size);

        expect(table.rows.last[1].text, text);
        expect(table.dense, dense);
      }
    });

    testWidgets('scrolls only when asked to', (tester) async {
      final fixed = await pumpTable(tester, window: desktopSize);
      final scrollable = await pumpTable(
        tester,
        window: desktopSize,
        scrollable: true,
      );

      expect(fixed.scrollable, isFalse);
      expect(scrollable.scrollable, isTrue);
    });
  });
}
