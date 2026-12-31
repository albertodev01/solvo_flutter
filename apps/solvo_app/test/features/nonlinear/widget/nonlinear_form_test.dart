import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  late List<(NonlinearField, String)> edits;
  late List<RootMethod> methods;
  late int submissions;

  setUp(() {
    edits = [];
    methods = [];
    submissions = 0;
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    RootMethod method = RootMethod.newton,
    Set<NonlinearField> invalidFields = const {},
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: NonlinearForm(
          texts: const {
            NonlinearField.function: 'x - 3',
            NonlinearField.firstStart: '4',
            NonlinearField.secondStart: '5',
            NonlinearField.tolerance: '1e-6',
            NonlinearField.maxSteps: '20',
          },
          method: method,
          invalidFields: invalidFields,
          onEdited: (field, text) => edits.add((field, text)),
          onMethodSelected: methods.add,
          onSubmitted: () => submissions++,
        ),
      ),
    );
  }

  List<String?> texts(WidgetTester tester) {
    return tester
        .widgetList<TextField>(find.byType(TextField))
        .map((field) => field.controller?.text)
        .toList();
  }

  group('NonlinearForm', () {
    testWidgets('has the fields that the method needs', (tester) async {
      await pumpForm(tester);
      expect(texts(tester), ['x - 3', '4', '1e-6', '20']);
      expect(find.text('Start x₀'), findsOneWidget);

      await pumpForm(tester, method: RootMethod.secant);
      expect(texts(tester), ['x - 3', '4', '5', '1e-6', '20']);
      expect(find.text('Start x₁'), findsOneWidget);

      await pumpForm(tester, method: RootMethod.brent);
      expect(texts(tester), ['x - 3', '4', '5', '1e-6', '20']);
      expect(
        find.text(tester.l10n.nonlinearUpperBoundLabel),
        findsOneWidget,
      );
    });

    testWidgets('keeps the second start while it is hidden', (tester) async {
      await pumpForm(tester, method: RootMethod.secant);
      await tester.enterText(find.byType(TextField).at(2), '9');

      await pumpForm(tester);
      expect(texts(tester), hasLength(4));

      await pumpForm(tester, method: RootMethod.brent);
      expect(texts(tester)[2], '9');
    });

    testWidgets('reports the edits of each field', (tester) async {
      await pumpForm(tester, method: RootMethod.brent);

      for (var index = 0; index < NonlinearField.values.length; index++) {
        await tester.enterText(find.byType(TextField).at(index), '$index');
      }

      expect(
        edits,
        NonlinearField.values.map((field) => (field, '${field.index}')),
      );
    });

    testWidgets('reports the method', (tester) async {
      await pumpForm(tester);

      await tester.tap(find.text('Brent'));

      expect(methods, [RootMethod.brent]);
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

    testWidgets('shows the errors of the fields', (tester) async {
      final l10n = tester.l10n;
      await pumpForm(tester);
      expect(find.text(l10n.nonlinearInvalidFunction), findsNothing);

      await pumpForm(
        tester,
        method: RootMethod.brent,
        invalidFields: NonlinearField.values.toSet(),
      );
      expect(find.text(l10n.nonlinearInvalidFunction), findsOneWidget);
      expect(find.text(l10n.nonlinearInvalidNumber), findsNWidgets(2));
      expect(find.text(l10n.nonlinearInvalidTolerance), findsOneWidget);
      expect(find.text(l10n.nonlinearInvalidMaxSteps(100)), findsOneWidget);
    });

    testWidgets('explains an ambiguous comma', (tester) async {
      await pumpForm(tester, invalidFields: {NonlinearField.firstStart});
      await tester.enterText(find.byType(TextField).at(1), '1,000');
      await pumpForm(tester, invalidFields: {NonlinearField.firstStart});

      expect(find.text(tester.l10n.ambiguousCommaError), findsOneWidget);
      expect(find.text(tester.l10n.nonlinearInvalidNumber), findsNothing);
    });
  });
}
