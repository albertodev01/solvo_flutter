import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  late List<Object> calls;

  setUp(() => calls = []);

  Future<void> pumpForm(
    WidgetTester tester, {
    int degree = 2,
    Map<int, String> texts = const {},
    Set<int> invalidPowers = const {},
    bool isWide = true,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: SingleChildScrollView(
          child: PolynomialForm(
            degree: degree,
            isAnyDegree: false,
            equation: 'equation',
            texts: texts,
            invalidPowers: invalidPowers,
            isWide: isWide,
            onDegreeChanged: (degree, {required isAnyDegree}) {
              calls.add((degree, isAnyDegree));
            },
            onCoefficientEdited: (power, text) => calls.add((power, text)),
            onCleared: () => calls.add('cleared'),
            onSubmitted: () => calls.add('submitted'),
          ),
        ),
      ),
    );
  }

  /// How many fields there are in each row.
  List<int> rowsOf(WidgetTester tester) {
    final counts = <double, int>{};
    for (final element in find.byType(SolvoCompactTextField).evaluate()) {
      final top = tester.getTopLeft(find.byWidget(element.widget)).dy;
      counts[top] = (counts[top] ?? 0) + 1;
    }
    return counts.values.toList();
  }

  group('PolynomialForm', () {
    testWidgets('has a field for each coefficient', (tester) async {
      await pumpForm(tester, degree: 3, texts: {3: '4', 0: '7'});
      final fields = tester
          .widgetList<SolvoCompactTextField>(find.byType(SolvoCompactTextField))
          .map((field) => (field.label, field.text, field.hintText));

      expect(fields, [
        ('x³', '4', '1'),
        ('x²', '', '0'),
        ('x', '', '0'),
        (tester.l10n.polynomialConstantLabel, '7', '0'),
      ]);
      expect(find.text('equation'), findsOneWidget);
    });

    testWidgets('has the fields in as many rows as they need', (tester) async {
      tester.setWindowSize(desktopSize);

      for (final (degree, isWide, rows) in [
        (4, true, [5]),
        (5, true, [5, 1]),
        (8, true, [5, 4]),
        (3, false, [4]),
        (4, false, [3, 2]),
        (8, false, [3, 3, 3]),
      ]) {
        await pumpForm(tester, degree: degree, isWide: isWide);

        expect(rowsOf(tester), rows, reason: 'degree $degree, wide: $isWide');
      }
    });

    testWidgets(
      'has smaller equations when they are long or in a narrow form',
      (
        tester,
      ) async {
        final sizes = <double?>[];
        for (final (degree, isWide) in [
          (4, true),
          (5, true),
          (4, false),
          (5, false),
        ]) {
          await pumpForm(tester, degree: degree, isWide: isWide);
          sizes.add(tester.widget<Text>(find.text('equation')).style?.fontSize);
        }

        expect(sizes, [26, 20, 22, 18]);
      },
    );

    testWidgets('reports what the user does', (tester) async {
      tester.setWindowSize(desktopSize);
      await pumpForm(tester);

      await tester.tap(find.text(tester.l10n.polynomialCubic));
      await tester.enterText(find.byType(TextField).at(1), '5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.tap(find.text(tester.l10n.polynomialClearAction));
      await tester.tap(find.text(tester.l10n.polynomialSubmitAction));

      expect(calls, [
        (3, false),
        (1, '5'),
        'submitted',
        'cleared',
        'submitted',
      ]);
    });

    testWidgets('explains what is not valid in place of the hint', (
      tester,
    ) async {
      await pumpForm(tester);
      expect(find.text(tester.l10n.polynomialInputHint), findsOneWidget);
      expect(find.byType(SolvoFeedback), findsNothing);

      await pumpForm(tester, invalidPowers: {2});
      final fields = tester
          .widgetList<SolvoCompactTextField>(find.byType(SolvoCompactTextField))
          .map((field) => field.errorText != null);

      expect(fields, [true, false, false]);
      expect(find.text(tester.l10n.polynomialInputHint), findsNothing);
      expect(find.text(tester.l10n.polynomialInvalidTitle), findsOneWidget);
      expect(find.text(tester.l10n.polynomialInvalidMessage), findsOneWidget);
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpForm(tester, texts: {2: '1,000'}, invalidPowers: {2});
      final field = tester.widget<SolvoCompactTextField>(
        find.byType(SolvoCompactTextField).first,
      );

      expect(field.errorText, tester.l10n.ambiguousCommaError);
      expect(find.text(tester.l10n.ambiguousCommaMessage), findsOneWidget);
    });
  });
}
