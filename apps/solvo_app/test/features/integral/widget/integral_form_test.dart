import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  late List<(IntegralField, String)> edits;
  late List<int> intervals;
  late int submissions;

  setUp(() {
    edits = [];
    intervals = [];
    submissions = 0;
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    Set<IntegralField> invalidFields = const {},
    RuleSelector? ruleSelector,
    String upperText = '3',
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: IntegralForm(
          functionText: 'x^2',
          lowerText: '1',
          upperText: upperText,
          invalidFields: invalidFields,
          intervals: 32,
          onEdited: (field, text) => edits.add((field, text)),
          onIntervalsChanged: intervals.add,
          onSubmitted: () => submissions++,
          ruleSelector: ruleSelector,
        ),
      ),
    );
  }

  group('IntegralForm', () {
    testWidgets('starts from the given texts', (tester) async {
      await pumpForm(tester);

      for (final text in ['x^2', '1', '3']) {
        expect(find.widgetWithText(TextField, text), findsOneWidget);
      }
    });

    testWidgets('reports the edits of each field', (tester) async {
      await pumpForm(tester);

      await tester.enterText(find.byType(TextField).at(0), 'x');
      await tester.enterText(find.byType(TextField).at(1), '0');
      await tester.enterText(find.byType(TextField).at(2), 'pi');

      expect(edits, [
        (IntegralField.function, 'x'),
        (IntegralField.lowerBound, '0'),
        (IntegralField.upperBound, 'pi'),
      ]);
    });

    testWidgets('submits with the button and the keyboard', (tester) async {
      await pumpForm(tester);

      await tester.tap(find.byType(SolvoButton));
      expect(submissions, 1);

      await tester.showKeyboard(find.byType(TextField).first);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(submissions, 2);
    });

    testWidgets('reports the number of intervals', (tester) async {
      await pumpForm(tester);

      await tester.tap(find.byType(Slider));
      await tester.pumpAndSettle();

      expect(intervals, isNotEmpty);
    });

    testWidgets('shows the errors of the fields', (tester) async {
      final l10n = tester.l10n;
      await pumpForm(tester);
      expect(find.text(l10n.integralInvalidFunction), findsNothing);
      expect(find.text(l10n.integralInvalidBound), findsNothing);

      await pumpForm(tester, invalidFields: IntegralField.values.toSet());
      expect(find.text(l10n.integralInvalidFunction), findsOneWidget);
      expect(find.text(l10n.integralInvalidBound), findsNWidgets(2));
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpForm(
        tester,
        upperText: '1,000',
        invalidFields: {IntegralField.upperBound},
      );

      expect(find.text(tester.l10n.ambiguousCommaError), findsOneWidget);
      expect(find.text(tester.l10n.integralInvalidBound), findsNothing);
    });

    testWidgets('has the button below the slider without rules', (
      tester,
    ) async {
      await pumpForm(tester);

      expect(
        tester.getTop(find.byType(SolvoButton)),
        greaterThan(tester.getBottom(find.byType(IntervalsSlider))),
      );
    });

    testWidgets('has the button beside the slider with rules', (tester) async {
      await pumpForm(
        tester,
        ruleSelector: RuleSelector(
          selected: IntegrationRule.simpson,
          onSelected: (_) {},
        ),
      );

      expect(find.byType(RuleSelector), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(SolvoButton)).dx,
        greaterThan(tester.getTopRight(find.byType(IntervalsSlider)).dx),
      );
    });
  });
}

extension on WidgetTester {
  double getTop(Finder finder) => getTopLeft(finder).dy;

  double getBottom(Finder finder) => getBottomLeft(finder).dy;
}
