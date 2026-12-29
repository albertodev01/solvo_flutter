import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpFactors(
    WidgetTester tester, {
    required Size size,
    Complex value = const Complex.fromReal(2),
    int columns = 2,
  }) {
    tester.setWindowSize(size);
    return tester.pumpWidget(
      TestMaterialApp(
        child: SingleChildScrollView(
          child: MatrixFactors(
            factors: ['L', 'U']
                .map(
                  (name) => MatrixFactor(
                    name: name,
                    values: [
                      [
                        ...List.filled(columns - 1, value),
                        const Complex.zero(),
                      ],
                      List.filled(columns, value),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  group('MatrixFactors', () {
    testWidgets('are side by side after their names on desktops', (
      tester,
    ) async {
      await pumpFactors(tester, size: desktopSize);
      final frames = find.byType(SolvoMatrixFrame);
      final name = tester.getRect(find.text('L ='));
      final first = tester.getRect(frames.first);
      final second = tester.getRect(frames.last);

      expect(name.right, lessThan(first.left));
      expect(first.right, lessThan(second.left));
      expect(first.top, second.top);
    });

    testWidgets('are below their names on phones, and scroll', (tester) async {
      await pumpFactors(
        tester,
        size: phoneSize,
        value: const Complex(-0.00811, 0.00705),
        columns: 5,
      );
      final frames = find.byType(SolvoMatrixFrame);
      final name = tester.getRect(find.text('L ='));
      final first = tester.getRect(frames.first);

      expect(name.bottom, lessThanOrEqualTo(first.top));
      expect(first.bottom, lessThan(tester.getRect(frames.last).top));
      expect(first.width, greaterThan(phoneSize.width));
      expect(tester.takeException(), isNull);

      await tester.dragFrom(
        Offset(phoneSize.width / 2, first.center.dy),
        const Offset(-200, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(frames.first).left, lessThan(first.left));
    });

    testWidgets('have lighter zeros', (tester) async {
      const colors = SolvoColors.light();
      await pumpFactors(tester, size: desktopSize);
      Color? colorOf(String text) {
        return tester.widget<Text>(find.text(text).first).style?.color;
      }

      expect(colorOf('0'), colors.textPrimary);
      expect(colorOf('2'), colors.textHeading);
    });

    testWidgets('have a line before the known values, and no name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.setWindowSize(desktopSize);
      await tester.pumpWidget(
        const TestMaterialApp(
          child: MatrixFactors(
            factors: [
              MatrixFactor(
                name: 'U | c',
                values: [
                  [
                    Complex.fromReal(2),
                    Complex.fromReal(1),
                    Complex.fromReal(5),
                  ],
                  [Complex.zero(), Complex.fromReal(3), Complex.fromReal(6)],
                ],
                isAugmented: true,
              ),
            ],
          ),
        ),
      );
      final line = tester.getRect(find.byType(TableCell).first);

      expect(find.text('U | c ='), findsNothing);
      expect(find.bySemanticsLabel('Matrix U | c'), findsOneWidget);
      expect(find.byType(TableCell), findsNWidgets(2));
      expect(line.left, greaterThan(tester.getRect(find.text('1')).right));
      expect(line.right, lessThan(tester.getRect(find.text('5')).left));
      handle.dispose();
    });

    testWidgets('are announced with their names', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpFactors(tester, size: desktopSize);

      expect(find.bySemanticsLabel('Matrix L'), findsOneWidget);
      expect(find.bySemanticsLabel('Matrix U'), findsOneWidget);
      handle.dispose();
    });
  });
}
