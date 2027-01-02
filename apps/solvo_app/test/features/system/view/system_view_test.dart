import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/systems.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpView(
    WidgetTester tester,
    Size size, {
    Map<String, String> parameters = const {},
    Locale locale = const Locale('en'),
  }) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        locale: locale,
        child: SystemView(parameters: parameters),
      ),
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> solve(WidgetTester tester) {
    return tapText(tester, tester.l10n.systemSubmitAction);
  }

  /// Types the values of the augmented matrix, where cells are fields.
  Future<void> enterRows(WidgetTester tester, List<List<String>> rows) async {
    for (final (index, text) in rows.expand((row) => row).indexed) {
      await tester.enterText(find.byType(TextField).at(index), text);
    }
  }

  Map<String, String> parametersOf(
    List<List<String>> rows, {
    SystemMethod method = SystemMethod.gauss,
  }) {
    return {
      'size': '${rows.length}',
      'cells': rows.expand((row) => row).join(';'),
      'method': method.name,
      'tol': '1e-10',
      'n': '50',
      'w': '1.1',
    };
  }

  Rect rectOf(WidgetTester tester, Type type) {
    return tester.getRect(find.byType(type));
  }

  const fiveRows = [
    ['10', '-1', '2', '0', '1', '9'],
    ['-1', '11', '-1', '3', '0', '25'],
    ['2', '-1', '10', '-1', '0', '-11'],
    ['0', '3', '-1', '8', '-2', '9'],
    ['1', '0', '0', '-2', '9', '26'],
  ];

  group('SystemView', () {
    testWidgets('types in the tapped cell after editing a setting', (
      tester,
    ) async {
      tester.setWindowSize(const Size(390, 2200));
      await tester.pumpSolvoApp(
        location: '/systems?size=2&cells=4;1;5;1;3;4&method=jacobi',
      );
      await tester.showKeyboard(find.byType(TextField).first);

      await tester.tap(find.byType(MatrixCellButton).first);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('7');
      await tester.pumpAndSettle();

      final fields = tester.widgetList<EditableText>(find.byType(EditableText));
      expect(fields.first.controller.text, '1e-10');
      expect(fields.last.controller.text, '7');
    });

    testWidgets('solves the system that the user types', (tester) async {
      await pumpView(tester, desktopSize);
      expect(find.text(tester.l10n.systemEmptyMessage), findsOneWidget);
      expect(find.byType(SystemGraph), findsNothing);

      await enterRows(tester, symmetricRows);
      await solve(tester);

      expect(find.text('x₁ = 1'), findsOneWidget);
      expect(find.text(tester.l10n.systemEliminationTitle), findsOneWidget);
      expect(find.byType(SystemGraph), findsOneWidget);
    });

    testWidgets('has two rows of cards above the graph on desktops', (
      tester,
    ) async {
      await pumpView(
        tester,
        desktopSize,
        parameters: parametersOf(symmetricRows),
      );
      await tester.pumpAndSettle();
      final form = rectOf(tester, SystemForm);
      final method = rectOf(tester, SystemMethodForm);
      final solution = rectOf(tester, SystemSolutionCard);
      final work = rectOf(tester, SystemWorkCard);

      expect(form.height, method.height);
      expect(form.width, greaterThan(method.width));
      expect(form.right, lessThan(method.left));
      expect(form.bottom, lessThan(solution.top));
      expect(solution.height, work.height);
      expect(solution.bottom, lessThan(rectOf(tester, SystemGraph).top));
    });

    testWidgets('has one column on tablets and phones', (tester) async {
      for (final size in const [Size(700, 1112), phoneSize]) {
        await pumpView(tester, size, parameters: parametersOf(symmetricRows));
        await tester.pumpAndSettle();
        final tops = [
          SystemForm,
          SystemMethodForm,
          SystemSolutionCard,
          SystemWorkCard,
          SystemGraph,
        ].map((type) => rectOf(tester, type).top);

        expect(tops, [...tops]..sort());
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('keeps the height of the method when it needs settings', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      final before = rectOf(tester, SystemMethodForm);

      await tapText(tester, SystemMethod.sor.label);

      expect(rectOf(tester, SystemMethodForm), before);
    });

    testWidgets('uses the settings of the iterative methods', (tester) async {
      await pumpView(tester, desktopSize);
      await enterRows(tester, symmetricRows);
      await tapText(tester, SystemMethod.jacobi.label);
      // After the six cells: the tolerance, the steps and the first start.
      await tester.enterText(find.byType(TextField).at(7), '1');
      await tester.enterText(find.byType(TextField).at(8), '9');

      await solve(tester);

      final message = find.text(tester.l10n.systemNotConvergedMessage(1));
      expect(message, findsOneWidget);
      expect(find.byType(StepTable), findsNothing);
    });

    testWidgets('solves the system from the keyboard', (tester) async {
      await pumpView(tester, desktopSize);
      await enterRows(tester, symmetricRows);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('x₁ = 1'), findsOneWidget);
    });

    testWidgets('only builds the sections that change', (tester) async {
      Widget widgetOf(Type type) => tester.widget(find.byType(type));

      await pumpView(tester, desktopSize);
      final emptySolution = widgetOf(SystemSolutionCard);
      final emptyWork = widgetOf(SystemWorkCard);
      await enterRows(tester, symmetricRows);
      await tester.pumpAndSettle();
      expect(widgetOf(SystemSolutionCard), same(emptySolution));
      expect(widgetOf(SystemWorkCard), same(emptyWork));

      final form = widgetOf(SystemForm);
      final methodForm = widgetOf(SystemMethodForm);
      await solve(tester);
      expect(find.byType(SystemGraph), findsOneWidget);
      expect(widgetOf(SystemForm), same(form));
      expect(widgetOf(SystemMethodForm), same(methodForm));
    });

    testWidgets('only builds the form that the user edits', (tester) async {
      Widget widgetOf(Type type) => tester.widget(find.byType(type));

      await pumpView(tester, desktopSize);
      await tapText(tester, SystemMethod.jacobi.label);

      final methodForm = widgetOf(SystemMethodForm);
      final oldForm = widgetOf(SystemForm);
      await enterRows(tester, symmetricRows);
      await tester.pumpAndSettle();
      expect(widgetOf(SystemMethodForm), same(methodForm));
      expect(widgetOf(SystemForm), isNot(same(oldForm)));

      // After the six cells: the tolerance, the steps and the first start.
      final form = widgetOf(SystemForm);
      for (final index in [6, 7, 8]) {
        await tester.enterText(find.byType(TextField).at(index), '1');
      }
      await tester.pumpAndSettle();
      expect(widgetOf(SystemForm), same(form));
      expect(widgetOf(SystemMethodForm), isNot(same(methodForm)));
    });

    testWidgets('says why a method can not solve the system', (tester) async {
      final l10n = tester.l10n;
      await pumpView(tester, desktopSize);
      await enterRows(tester, const [
        ['0', 'i', '1'],
        ['1', '2', '3'],
      ]);

      await tapText(tester, SystemMethod.jacobi.label);
      await solve(tester);
      expect(find.text(l10n.systemZeroOnDiagonalMessage), findsOneWidget);

      await tapText(tester, SystemMethod.gauss.label);
      expect(find.byType(SolvoFeedback), findsNothing);
      await solve(tester);
      expect(find.byType(ResultTile), findsNWidgets(2));
      expect(find.byType(SystemGraph), findsNothing);
    });

    testWidgets('shows the steps of a system with complex values', (
      tester,
    ) async {
      for (final size in [desktopSize, phoneSize]) {
        await pumpView(
          tester,
          size,
          parameters: {
            ...parametersOf(const [
              ['4', 'i', '3'],
              ['i', '4', '5i'],
            ]),
            'method': SystemMethod.jacobi.name,
          },
        );

        final table = tester.widget<StepTable>(find.byType(StepTable));
        expect(table.steps[1].formatValues(), ['0.75', '1.25i']);
        expect(find.byType(ResultTile), findsNWidgets(2));
      }
    });

    testWidgets('removes the solution when the size changes', (tester) async {
      await pumpView(
        tester,
        desktopSize,
        parameters: parametersOf(symmetricRows),
      );

      await tapText(tester, '3 x 3');

      expect(find.byType(ResultTile), findsNothing);
      expect(find.byType(MatrixCell), findsNWidgets(12));
    });

    testWidgets('has an entry bar for the cells on phones', (tester) async {
      await pumpView(tester, phoneSize);
      expect(find.byType(MatrixEntryBar), findsNothing);

      await tester.tap(find.byType(MatrixCellButton).at(2));
      await tester.pumpAndSettle();
      final bar = tester.widget<MatrixEntryBar>(find.byType(MatrixEntryBar));
      expect(bar.label, tester.l10n.systemKnownValueLabel(1));
      await tester.enterText(
        find.descendant(
          of: find.byType(MatrixEntryBar),
          matching: find.byType(TextField),
        ),
        '5',
      );
      await tester.pump();
      expect(
        tester
            .widget<MatrixCellButton>(find.byType(MatrixCellButton).at(2))
            .text,
        '5',
      );

      bar.onDone();
      await tester.pumpAndSettle();
      expect(find.byType(MatrixEntryBar), findsNothing);
    });

    testWidgets('does not overflow with five unknowns on any window', (
      tester,
    ) async {
      for (final size in const [
        Size(320, 480),
        Size(600, 400),
        Size(850, 500),
        Size(1200, 500),
      ]) {
        for (final method in [SystemMethod.lu, SystemMethod.sor]) {
          await pumpView(
            tester,
            size,
            parameters: parametersOf(fiveRows, method: method),
          );
          await tester.pumpAndSettle();

          expect(find.byType(ResultTile), findsNWidgets(5));
          expect(tester.takeException(), isNull);

          // Starts the next iteration with a new bloc.
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    });

    testWidgets('fits on small phones in Italian', (tester) async {
      await pumpView(
        tester,
        const Size(320, 568),
        locale: const Locale('it'),
        parameters: parametersOf(fiveRows, method: SystemMethod.jacobi),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ToolPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
