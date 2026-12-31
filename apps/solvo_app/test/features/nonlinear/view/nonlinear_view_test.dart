// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpView(
    WidgetTester tester,
    Size size, {
    Locale locale = const Locale('en'),
  }) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(locale: locale, child: NonlinearView()),
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  /// Looks for the root of [function] with bisection, which takes 34 steps
  /// with the default values.
  Future<void> bisect(
    WidgetTester tester, {
    String function = 'cos(x) - x',
    String lower = '0',
    String upper = '1',
  }) async {
    await tapText(tester, tester.l10n.nonlinearBisectionMethod);
    await tester.enterText(find.byType(TextField).at(0), function);
    await tester.enterText(find.byType(TextField).at(1), lower);
    await tester.enterText(find.byType(TextField).at(2), upper);
    await tapText(tester, tester.l10n.nonlinearSubmitAction);
  }

  Rect rectOf(WidgetTester tester, Type type) {
    return tester.getRect(find.byType(type));
  }

  EquationsGraph graph(WidgetTester tester) {
    return tester.widget(find.byType(EquationsGraph));
  }

  group('NonlinearView', () {
    testWidgets('has the results beside the input on desktops', (tester) async {
      await pumpView(tester, desktopSize);
      await bisect(tester);
      final form = rectOf(tester, NonlinearForm);
      final graph = rectOf(tester, NonlinearGraph);

      expect(find.text('0.7390851332'), findsWidgets);
      expect(form.right, lessThan(rectOf(tester, NonlinearResult).left));
      expect(form.bottom, lessThan(graph.top));
      expect(graph.height, graph.width / 2);
    });

    testWidgets('has guesses that scroll and do not change the height on '
        'desktops', (tester) async {
      await pumpView(tester, desktopSize);
      await tapText(tester, tester.l10n.nonlinearBisectionMethod);
      final before = rectOf(tester, NonlinearForm).size;

      await bisect(tester);

      final form = rectOf(tester, NonlinearForm);
      expect(form.size, before);
      expect(rectOf(tester, GuessTable).bottom, lessThan(form.bottom));
      expect(
        tester.widget<GuessTable>(find.byType(GuessTable)).scrollable,
        isTrue,
      );
      expect(
        tester.getRect(find.text('34').last).top,
        greaterThan(form.bottom),
      );
    });

    testWidgets('has the guesses in a short list below the input on tablets', (
      tester,
    ) async {
      await pumpView(tester, const Size(700, 1112));
      await bisect(tester);
      final table = rectOf(tester, GuessTable);

      expect(table.top, greaterThan(rectOf(tester, NonlinearForm).bottom));
      expect(table.bottom, lessThan(rectOf(tester, NonlinearGraph).top));
      expect(table.height, closeTo(280, 1e-6));
    });

    testWidgets('has every guess below the graph on phones', (tester) async {
      await pumpView(tester, phoneSize);
      await bisect(tester);
      final result = rectOf(tester, NonlinearResult);
      final graph = rectOf(tester, NonlinearGraph);
      expect(rectOf(tester, NonlinearForm).bottom, lessThan(result.top));
      expect(result.bottom, lessThan(graph.top));

      await tester.scrollPageTo(find.byType(GuessTable));
      expect(
        tester.getRect(find.byType(NonlinearGraph, skipOffstage: false)).bottom,
        lessThan(rectOf(tester, GuessTable).top),
      );
      expect(
        tester.widget<GuessTable>(find.byType(GuessTable)).scrollable,
        isFalse,
      );
      expect(rectOf(tester, GuessTable).height, greaterThan(34 * 20));
    });

    testWidgets('only builds the guesses when scrolling on phones', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await tester.tap(find.text(tester.l10n.nonlinearBisectionMethod));
      await tester.pumpAndSettle();
      for (final (index, text) in ['cos(x) - x', '0', '1'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }
      // The page is still at the top, unlike after `bisect`.
      await tester.tap(find.text(tester.l10n.nonlinearSubmitAction));
      await tester.pumpAndSettle();
      expect(find.text('0.7390851332'), findsWidgets);
      expect(find.byType(GuessTable, skipOffstage: false), findsNothing);

      await tester.scrollPageTo(find.byType(GuessTable));
      expect(find.byType(GuessTable), findsOneWidget);
    });

    testWidgets('keeps the view of the graph after scrolling away on phones', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      await bisect(tester);
      await tester.scrollPageTo(find.byType(EquationsGraph));
      final controller = graph(tester).controller!..zoomIn();
      final moved = controller.value;

      await tester.scrollPageTo(find.text('34'));
      expect(find.byType(EquationsGraph), findsNothing);

      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollPageTo(find.byType(EquationsGraph));
      expect(graph(tester).controller, same(controller));
      expect(controller.value, moved);
    });

    testWidgets('has no table before the first calculation', (tester) async {
      for (final size in [phoneSize, tabletSize, desktopSize]) {
        await pumpView(tester, size);

        expect(find.text(tester.l10n.nonlinearEmptyMessage), findsOneWidget);
        expect(find.byType(GuessTable), findsNothing);
        expect(graph(tester).functions, isEmpty);
      }
    });

    testWidgets('keeps the input and the root when the layout changes', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      await bisect(tester);

      tester.setWindowSize(phoneSize);
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.controller?.text, 'cos(x) - x');
      await tester.scrollPageTo(find.byType(GuessTable));
      expect(find.byType(GuessTable), findsOneWidget);
    });

    testWidgets('removes the results after an edit or with another method', (
      tester,
    ) async {
      await pumpView(tester, desktopSize);
      await bisect(tester);

      await tester.enterText(find.byType(TextField).first, 'x');
      await tester.pumpAndSettle();
      expect(find.byType(GuessTable), findsNothing);

      await tapText(tester, tester.l10n.nonlinearSubmitAction);
      expect(find.byType(GuessTable), findsOneWidget);

      await tapText(tester, tester.l10n.nonlinearBrentMethod);
      expect(find.byType(GuessTable), findsNothing);
      expect(graph(tester).functions, isEmpty);
    });

    testWidgets('only builds the sections that change', (tester) async {
      Widget widgetOf(Type type) => tester.widget(find.byType(type));

      for (final size in [phoneSize, const Size(700, 1112), desktopSize]) {
        await pumpView(tester, size);
        final emptyResult = widgetOf(NonlinearResult);
        for (final (index, text) in ['cos(x) - x', '1'].indexed) {
          await tester.enterText(find.byType(TextField).at(index), text);
        }
        await tester.pumpAndSettle();
        expect(widgetOf(NonlinearResult), same(emptyResult));

        final form = widgetOf(NonlinearForm);
        await tapText(tester, tester.l10n.nonlinearSubmitAction);
        expect(widgetOf(NonlinearForm), same(form));
        await tester.scrollPageTo(find.byType(GuessTable));
        expect(find.byType(GuessTable), findsOneWidget);

        // Starts the next iteration with a new bloc.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('shows what is not valid', (tester) async {
      await pumpView(tester, phoneSize);
      await bisect(tester, function: 'foo(', upper: '');

      expect(find.text(tester.l10n.nonlinearInvalidFunction), findsOneWidget);
      expect(find.text(tester.l10n.nonlinearInvalidNumber), findsOneWidget);
    });

    testWidgets('does not overflow with a warning and the guesses on any '
        'window', (tester) async {
      for (final size in const [
        Size(320, 480),
        Size(600, 400),
        Size(850, 500),
        Size(1200, 500),
      ]) {
        await pumpView(tester, size);
        await bisect(tester, function: '1/x', lower: '-1', upper: '2');

        await tester.scrollPageTo(find.byType(SolvoFeedback));
        expect(find.byType(SolvoFeedback), findsOneWidget);
        await tester.scrollPageTo(find.byType(GuessTable));
        expect(find.byType(GuessTable), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Starts the next iteration with a new bloc.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('fits on small phones in Italian', (tester) async {
      await pumpView(
        tester,
        const Size(320, 568),
        locale: const Locale('it'),
      );

      expect(find.byType(ToolPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
