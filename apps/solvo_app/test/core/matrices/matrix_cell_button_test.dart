import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  const colors = SolvoColors.light();
  const label = 'Row 1, column 1';
  late int taps;

  setUp(() => taps = 0);

  Future<void> pumpCell(
    WidgetTester tester, {
    String text = '',
    bool isSelected = false,
    bool isInvalid = false,
    double offset = 0,
    Color? fillColor,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(top: offset, bottom: 1000),
            child: MatrixCellButton(
              label: label,
              text: text,
              isSelected: isSelected,
              isInvalid: isInvalid,
              onPressed: () => taps++,
              fillColor: fillColor,
            ),
          ),
        ),
      ),
    );
  }

  Material materialOf(WidgetTester tester) {
    return tester.widget<Material>(
      find.descendant(
        of: find.byType(MatrixCellButton),
        matching: find.byType(Material),
      ),
    );
  }

  Color borderColor(WidgetTester tester) {
    return (materialOf(tester).shape! as RoundedRectangleBorder).side.color;
  }

  group('MatrixCellButton', () {
    testWidgets('shows the text, or zero when it is empty', (tester) async {
      await pumpCell(tester, text: '3+2i');
      expect(find.text('3+2i'), findsOneWidget);

      await pumpCell(tester);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('reports the taps', (tester) async {
      await pumpCell(tester);

      await tester.tap(find.byType(MatrixCellButton));

      expect(taps, 1);
    });

    testWidgets('has another border when selected or not valid', (
      tester,
    ) async {
      await pumpCell(tester);
      expect(borderColor(tester), colors.border);

      await pumpCell(tester, isSelected: true);
      expect(borderColor(tester), colors.accent);

      await pumpCell(tester, isSelected: true, isInvalid: true);
      expect(borderColor(tester), colors.error);
    });

    testWidgets('has the given background while it is not selected', (
      tester,
    ) async {
      await pumpCell(tester);
      expect(materialOf(tester).color, colors.background);

      await pumpCell(tester, fillColor: Colors.white);
      expect(materialOf(tester).color, Colors.white);

      await pumpCell(tester, fillColor: Colors.black, isSelected: true);
      expect(materialOf(tester).color, colors.surfaceFocused);
    });

    testWidgets('is announced with its value and its error', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCell(tester, text: 'x', isSelected: true, isInvalid: true);

      expect(
        tester.getSemantics(find.byType(MatrixCellButton)),
        isSemantics(
          label: label,
          value: 'x',
          hint: tester.l10n.matrixInvalidCell,
          isButton: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('announces an ambiguous comma', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCell(tester, text: '1,000', isInvalid: true);

      expect(
        tester.getSemantics(find.byType(MatrixCellButton)),
        isSemantics(hint: tester.l10n.ambiguousCommaError),
      );
      handle.dispose();
    });

    testWidgets('scrolls into view when it is selected', (tester) async {
      tester.setWindowSize(const Size(390, 400));
      await pumpCell(tester, offset: 900);
      expect(find.text('0').hitTestable(), findsNothing);

      await pumpCell(tester, offset: 900, isSelected: true);
      await tester.pumpAndSettle();
      expect(find.text('0').hitTestable(), findsOneWidget);
    });

    testWidgets('stays in view when the window gets smaller', (tester) async {
      tester.setWindowSize(const Size(390, 1000));
      await pumpCell(tester, offset: 900, isSelected: true);
      expect(find.text('0').hitTestable(), findsOneWidget);

      tester.setWindowSize(const Size(390, 400));
      await tester.pumpAndSettle();
      expect(find.text('0').hitTestable(), findsOneWidget);
    });
  });
}
