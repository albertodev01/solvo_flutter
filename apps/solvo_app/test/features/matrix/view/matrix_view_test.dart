// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/matrices/matrices.dart';
import 'package:solvo_app/features/matrix/matrix.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpView(WidgetTester tester, Size size) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: MatrixView(),
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> analyze(WidgetTester tester, List<String> texts) async {
    for (final (index, text) in texts.indexed) {
      await tester.enterText(find.byType(TextField).at(index), text);
    }
    await tapVisible(tester, find.text(tester.l10n.matrixSubmitAction));
  }

  /// Also finds the cards that aren't built yet, unlike [tapVisible].
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> analyzeOnPhone(WidgetTester tester) async {
    final form = tester.widget<MatrixForm>(find.byType(MatrixForm));
    for (final (index, text) in ['4', '1', '1', '3'].indexed) {
      form.onCellEdited((row: index ~/ 2, column: index % 2), text);
    }
    await tapVisible(tester, find.text(tester.l10n.matrixSubmitAction));
  }

  group('MatrixView', () {
    testWidgets('has the input beside the properties on desktops', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      await analyze(tester, ['4', '1', '1', '3']);
      final form = tester.getRect(find.byType(MatrixForm));
      final properties = tester.getRect(find.byType(MatrixProperties));
      final decompositions = tester.getRect(find.byType(MatrixDecompositions));
      final related = tester.getRect(find.byType(MatrixRelated));

      expect(form.right, lessThan(properties.left));
      expect(form.height, properties.height);
      expect(form.bottom, lessThan(decompositions.top));
      expect(decompositions.bottom, lessThan(related.top));
    });

    testWidgets('has one column on narrow tablets and phones', (
      tester,
    ) async {
      for (final size in [const Size(700, 1112), phoneSize]) {
        await pumpView(tester, size);
        final form = tester.getRect(find.byType(MatrixForm));
        final properties = tester.getRect(find.byType(MatrixProperties));

        expect(form.bottom, lessThan(properties.top));
        expect(form.width, properties.width);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('has no results until the user asks for them', (tester) async {
      await pumpView(tester, desktopSize);
      await tester.enterText(find.byType(TextField).first, '4');
      await tester.pumpAndSettle();

      expect(find.text(tester.l10n.matrixEmptyMessage), findsOneWidget);
      expect(find.byType(MatrixRelated), findsNothing);
      expect(find.byType(MatrixDecompositions), findsNothing);
    });

    testWidgets('removes the results after an edit or another size', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      await analyze(tester, ['4', '1', '1', '3']);
      expect(find.byType(MatrixDecompositions), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '5');
      await tester.pumpAndSettle();
      expect(find.byType(MatrixDecompositions), findsNothing);

      await tapVisible(tester, find.text(tester.l10n.matrixSubmitAction));
      expect(find.byType(MatrixDecompositions), findsOneWidget);

      await tapVisible(tester, find.text('3 x 3'));
      expect(find.byType(MatrixDecompositions), findsNothing);
      expect(find.byType(SolvoCompactTextField), findsNWidgets(9));
      expect(find.widgetWithText(SolvoCompactTextField, '5'), findsOneWidget);
    });

    testWidgets('shows the tapped decomposition', (tester) async {
      await pumpView(tester, desktopSize);
      await analyze(tester, ['4', '1', '1', '3']);

      await tapVisible(tester, find.text('Cholesky'));

      expect(find.text('Lᵀ ='), findsOneWidget);
    });

    testWidgets('only builds the sections that change', (tester) async {
      Widget widgetOf(Type type) => tester.widget(find.byType(type));

      await pumpView(tester, desktopSize);
      final emptyProperties = widgetOf(MatrixProperties);
      for (final (index, text) in ['4', '1', '1', '3'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }
      await tester.pumpAndSettle();
      expect(widgetOf(MatrixProperties), same(emptyProperties));

      final form = widgetOf(MatrixForm);
      await tapVisible(tester, find.text(tester.l10n.matrixSubmitAction));
      final properties = widgetOf(MatrixProperties);
      expect(properties, isNot(same(emptyProperties)));
      expect(widgetOf(MatrixForm), same(form));

      final related = widgetOf(MatrixRelated);
      await tapVisible(tester, find.text('Cholesky'));
      expect(widgetOf(MatrixProperties), same(properties));
      expect(widgetOf(MatrixRelated), same(related));
      expect(widgetOf(MatrixForm), same(form));
    });

    testWidgets('shows which cells are not valid', (tester) async {
      await pumpView(tester, desktopSize);
      await analyze(tester, ['4', '3+']);

      expect(find.text(tester.l10n.matrixInvalidTitle), findsOneWidget);
      expect(find.byType(MatrixDecompositions), findsNothing);
    });

    testWidgets('edits the cells from the bar on phones', (tester) async {
      await pumpView(tester, phoneSize);
      expect(find.byType(MatrixEntryBar), findsNothing);

      await tester.tap(find.byType(MatrixCellButton).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '3');
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '2');
      await tester.tap(find.text('i'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tester.l10n.matrixDoneAction));
      await tester.pumpAndSettle();

      expect(find.byType(MatrixEntryBar), findsNothing);
      expect(
        tester
            .widgetList<MatrixCellButton>(find.byType(MatrixCellButton))
            .map((button) => button.text),
        ['3', '2i', '', ''],
      );
    });

    testWidgets('only builds what is needed on phones', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await analyzeOnPhone(tester);
      expect(find.byType(MatrixRelated, skipOffstage: false), findsNothing);

      final form = tester.widget(find.byType(MatrixForm, skipOffstage: false));
      tester
          .element(find.byType(MatrixForm, skipOffstage: false))
          .read<MatrixBloc>()
          .add(MatrixSubmitted());
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(MatrixForm, skipOffstage: false)),
        same(form),
      );

      await scrollTo(tester, find.byType(MatrixRelated));
      expect(find.byType(MatrixRelated), findsOneWidget);
    });

    testWidgets('scrolls to the next cell from the end of the page', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await analyzeOnPhone(tester);
      await tester.tap(find.byType(MatrixCellButton).first);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byType(MatrixRelated));
      expect(find.byType(MatrixCellButton).hitTestable(), findsNothing);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(MatrixCellButton).at(1).hitTestable(), findsOneWidget);
    });

    testWidgets('keeps the results when a phone rotates', (tester) async {
      await pumpView(tester, phoneSize);
      await analyzeOnPhone(tester);

      tester.setWindowSize(phoneSize.flipped);
      await tester.pumpAndSettle();
      expect(find.byType(MatrixRelated, skipOffstage: false), findsOneWidget);
      expect(find.widgetWithText(SolvoCompactTextField, '4'), findsOneWidget);

      tester.setWindowSize(phoneSize);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MatrixCellButton, '4'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the matrix when the layout changes', (tester) async {
      await pumpView(tester, desktopSize);
      await analyze(tester, ['4', '1', '1', '3']);

      tester.setWindowSize(phoneSize);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(MatrixCellButton, '4'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
    });

    testWidgets('does not overflow with a full matrix on any window', (
      tester,
    ) async {
      for (final size in const [
        Size(320, 480),
        Size(600, 400),
        Size(1200, 500),
      ]) {
        await pumpView(tester, size);
        await tapVisible(tester, find.text('5 x 5'));

        final form = tester.widget<MatrixForm>(find.byType(MatrixForm));
        for (var index = 0; index < 25; index++) {
          form.onCellEdited(
            (row: index ~/ 5, column: index % 5),
            '${index * index}/7-${index + 1}/3i',
          );
        }
        await tapVisible(tester, find.text(tester.l10n.matrixSubmitAction));

        await scrollTo(tester, find.byType(MatrixDecompositions));
        for (final decomposition in Decomposition.values) {
          await tapVisible(tester, find.text(decomposition.label(tester.l10n)));
        }
        expect(find.byType(MatrixDecompositions), findsOneWidget);
        await scrollTo(tester, find.byType(MatrixRelated));
        expect(tester.takeException(), isNull);

        // Starts the next iteration with a new bloc.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  });
}
