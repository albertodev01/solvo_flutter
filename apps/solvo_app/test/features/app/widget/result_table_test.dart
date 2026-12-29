import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  Future<void> pumpTable(
    WidgetTester tester, {
    int rowCount = 3,
    bool scrollable = false,
    bool dense = false,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox(
            width: 300,
            height: scrollable ? 200 : null,
            child: ResultTable(
              columnFlexes: const [1, 2],
              headers: const ['n', 'value'],
              rows: List.generate(
                rowCount,
                (row) => [
                  (text: 'row $row', emphasized: false),
                  (text: '${row * 1000}', emphasized: true),
                ],
              ),
              scrollable: scrollable,
              dense: dense,
            ),
          ),
        ),
      ),
    );
  }

  group('ResultTable', () {
    testWidgets('has smaller text when dense', (tester) async {
      double? fontSize() {
        return tester.widget<Text>(find.text('row 0')).style?.fontSize;
      }

      await pumpTable(tester);
      expect(fontSize(), 15);

      await pumpTable(tester, dense: true);
      expect(fontSize(), 12);
    });

    testWidgets('shows the header above the rows', (tester) async {
      await pumpTable(tester);

      expect(
        tester.getRect(find.text('n')).bottom,
        lessThan(tester.getRect(find.text('row 0')).top),
      );
      expect(find.text('2000'), findsOneWidget);
      expect(find.byType(Scrollbar), findsNothing);
    });

    testWidgets('aligns the first column to the start and the others to the '
        'end', (tester) async {
      await pumpTable(tester);

      double left(String text) => tester.getRect(find.text(text)).left;
      double right(String text) => tester.getRect(find.text(text)).right;
      expect(left('n'), left('row 0'));
      expect(right('value'), closeTo(right('1000'), 1e-6));
      expect(right('0'), closeTo(right('1000'), 1e-6));
    });

    testWidgets('makes the emphasized cells stand out', (tester) async {
      await pumpTable(tester);

      final plain = tester.widget<Text>(find.text('row 1')).style!;
      final emphasized = tester.widget<Text>(find.text('1000')).style!;
      expect(emphasized.color, isNot(plain.color));
      expect(emphasized.fontWeight, FontWeight.w800);
    });

    testWidgets('scrolls the rows and keeps the header in place', (
      tester,
    ) async {
      await pumpTable(tester, rowCount: 30, scrollable: true);
      final header = tester.getRect(find.text('n'));
      final table = tester.getRect(find.byType(ResultTable));
      expect(tester.getRect(find.text('row 29')).top, greaterThan(200));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -5000),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(find.text('n')), header);
      expect(
        tester.getRect(find.text('row 29')).bottom,
        lessThanOrEqualTo(table.bottom),
      );
    });

    testWidgets(
      'has a single scrollbar, always visible, on every platform',
      (tester) async {
        await pumpTable(tester, rowCount: 30, scrollable: true);
        await tester.pumpAndSettle();

        final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
        expect(scrollbar.thumbVisibility, isTrue);
      },
      variant: TargetPlatformVariant.all(),
    );
  });
}
