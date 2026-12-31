import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  const failure = SystemFailure(
    method: SystemMethod.cholesky,
    reason: SystemFailureReason.notSymmetric,
  );
  late List<SystemMethod> methods;
  late List<(SystemField, String)> edits;
  late List<(int, String)> starts;
  late int submissions;

  setUp(() {
    methods = [];
    edits = [];
    starts = [];
    submissions = 0;
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    SystemMethod method = SystemMethod.gauss,
    Set<SystemField> invalidFields = const {},
    Set<int> invalidStarts = const {},
    String start = '7',
    SystemFailure? failure,
    double? height,
  }) {
    tester.setWindowSize(desktopSize);

    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: SizedBox(
            width: 480,
            height: height,
            child: SystemMethodForm(
              size: 2,
              method: method,
              texts: const SystemState().texts,
              starts: {1: start},
              invalidFields: invalidFields,
              invalidStarts: invalidStarts,
              failure: failure,
              fillsHeight: height != null,
              onMethodSelected: methods.add,
              onFieldEdited: (field, text) => edits.add((field, text)),
              onStartEdited: (index, text) => starts.add((index, text)),
              onSubmitted: () => submissions++,
            ),
          ),
        ),
      ),
    );
  }

  group('SystemMethodForm', () {
    testWidgets('has every method and reports the tapped one', (tester) async {
      await pumpForm(tester);

      final chips = tester.widgetList<SolvoChip>(find.byType(SolvoChip));
      expect(
        chips.map((chip) => chip.label),
        SystemMethod.values.map((method) => method.label),
      );
      expect(chips.map((chip) => chip.selected), [
        true,
        ...List.filled(5, false),
      ]);

      await tester.tap(find.text('Cholesky'));
      expect(methods, [SystemMethod.cholesky]);
    });

    testWidgets('has only the settings that the method needs', (tester) async {
      await pumpForm(tester);
      expect(find.byType(TextField), findsNothing);

      await pumpForm(tester, method: SystemMethod.jacobi);
      expect(find.byType(TextField), findsNWidgets(4));
      expect(find.text(tester.l10n.systemRelaxationLabel), findsNothing);

      await pumpForm(tester, method: SystemMethod.sor);
      expect(find.byType(TextField), findsNWidgets(5));
      expect(find.text(tester.l10n.systemRelaxationLabel), findsOneWidget);
    });

    testWidgets('keeps the texts in their fields when the method changes', (
      tester,
    ) async {
      List<String?> fieldTexts() {
        return tester
            .widgetList<SolvoTextField>(find.byType(SolvoTextField))
            .map((field) => field.controller?.text)
            .toList();
      }

      await pumpForm(tester, method: SystemMethod.jacobi);
      expect(fieldTexts(), ['1e-10', '50', '', '7']);

      await pumpForm(tester, method: SystemMethod.sor);
      expect(fieldTexts(), ['1.1', '1e-10', '50', '', '7']);

      await pumpForm(tester, method: SystemMethod.jacobi);
      expect(fieldTexts(), ['1e-10', '50', '', '7']);
    });

    testWidgets('reports the edits of the settings', (tester) async {
      await pumpForm(tester, method: SystemMethod.sor);

      for (final (index, text) in ['1.5', '1e-3', '9', '4'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }

      expect(edits, [
        (SystemField.relaxation, '1.5'),
        (SystemField.tolerance, '1e-3'),
        (SystemField.maxSteps, '9'),
      ]);
      expect(starts, [(0, '4')]);
    });

    testWidgets('can be submitted from the button and the fields', (
      tester,
    ) async {
      await pumpForm(tester, method: SystemMethod.jacobi);

      await tester.tap(find.byType(SolvoButton));
      for (final field in [
        find.byType(TextField).first,
        find.byType(TextField).last,
      ]) {
        await tester.showKeyboard(field);
        await tester.testTextInput.receiveAction(TextInputAction.done);
      }

      expect(submissions, 3);
    });

    testWidgets('marks the settings that are not valid', (tester) async {
      final l10n = tester.l10n;
      await pumpForm(
        tester,
        method: SystemMethod.sor,
        invalidFields: SystemField.values.toSet(),
        invalidStarts: const {1},
      );

      expect(find.text(l10n.systemInvalidRelaxation), findsOneWidget);
      expect(find.text(l10n.systemInvalidTolerance), findsOneWidget);
      expect(
        find.text(l10n.systemInvalidMaxSteps(maxStepsLimit)),
        findsOneWidget,
      );
      final cells = tester.widgetList<SolvoCompactTextField>(
        find.byType(SolvoCompactTextField),
      );
      expect(cells.map((cell) => cell.errorText != null), [false, true]);
      expect(cells.map((cell) => cell.text), ['', '7']);
    });

    testWidgets('explains the ambiguous commas', (tester) async {
      const invalidFields = {SystemField.tolerance};
      await pumpForm(tester, method: SystemMethod.jacobi);
      await tester.enterText(find.byType(TextField).first, '1,000');
      await pumpForm(
        tester,
        method: SystemMethod.jacobi,
        invalidFields: invalidFields,
        invalidStarts: const {1},
        start: '1,000',
      );

      expect(find.text(tester.l10n.ambiguousCommaError), findsOneWidget);
      final cell = tester.widget<SolvoCompactTextField>(
        find.byType(SolvoCompactTextField).last,
      );
      expect(cell.errorText, tester.l10n.ambiguousCommaError);
    });

    testWidgets('says why the method failed', (tester) async {
      await pumpForm(tester, failure: failure);

      expect(find.text(failure.title(tester.l10n)), findsOneWidget);
      expect(find.text(failure.message(tester.l10n)), findsOneWidget);
    });

    testWidgets('scrolls the settings but not the button', (tester) async {
      await pumpForm(tester, method: SystemMethod.sor, height: 390);
      final button = tester.getRect(find.byType(SolvoButton));
      final card = tester.getRect(find.byType(SystemMethodForm));
      final divider = tester.getRect(find.byType(SectionDivider));
      final last = find.byType(TextField).last;
      expect(tester.getRect(last).bottom, greaterThan(divider.top));

      await tester.ensureVisible(last);
      await tester.pumpAndSettle();

      expect(tester.getRect(last).bottom, lessThanOrEqualTo(divider.top));
      expect(tester.getRect(find.byType(SolvoButton)), button);
      expect(button.bottom, lessThan(card.bottom));
      expect(divider.bottom, lessThan(button.top));
    });

    testWidgets('scrolls back to the message when the method fails', (
      tester,
    ) async {
      await pumpForm(tester, method: SystemMethod.sor, height: 390);
      await tester.ensureVisible(find.byType(TextField).last);
      await tester.pumpAndSettle();

      await pumpForm(
        tester,
        method: SystemMethod.sor,
        height: 390,
        failure: failure,
      );
      await tester.pumpAndSettle();

      final panel = tester.getRect(find.byType(ScrollPanel));
      final message = tester.getRect(find.byType(SolvoFeedback));
      expect(message.top, greaterThanOrEqualTo(panel.top - 1e-6));
      expect(message.top, lessThan(panel.bottom));
    });
  });
}
