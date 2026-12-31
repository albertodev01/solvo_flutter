// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpView(WidgetTester tester, Size size) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: IntegralView(),
      ),
    );
  }

  Future<void> integrate(
    WidgetTester tester, {
    String function = 'x * sin(x)',
    String lower = '0',
    String upper = 'pi',
  }) async {
    await tester.enterText(find.byType(TextField).at(0), function);
    await tester.enterText(find.byType(TextField).at(1), lower);
    await tester.enterText(find.byType(TextField).at(2), upper);

    final button = find.widgetWithText(
      SolvoButton,
      tester.l10n.integralSubmitAction,
    );
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('IntegralView', () {
    testWidgets('has the input beside the results on desktops', (tester) async {
      await pumpView(tester, desktopSize);
      await integrate(tester);
      final form = tester.getRect(find.byType(IntegralForm));
      final table = tester.getRect(find.byType(RuleTable));
      final graph = tester.getRect(find.byType(IntegralGraph));

      expect(find.text(tester.l10n.integralTitle), findsOneWidget);
      expect(form.right, lessThan(table.left));
      expect(form.bottom, lessThan(graph.top));
      expect(graph.height, graph.width / 2);
      expect(find.byType(RuleSelector), findsOneWidget);
      expect(find.byType(RuleList), findsNothing);
    });

    testWidgets('has the graph above the input on tablets', (tester) async {
      await pumpView(tester, tabletSize);
      final graph = tester.getRect(find.byType(IntegralGraph));
      final form = tester.getRect(find.byType(IntegralForm));
      final rules = tester.getRect(find.byType(RuleList));

      expect(graph.bottom, lessThan(form.top));
      expect(form.right, lessThan(rules.left));
      expect(form.top, rules.top);
    });

    testWidgets('has the rules below the input on narrow tablets', (
      tester,
    ) async {
      await pumpView(tester, const Size(600, 1000));
      final form = tester.getRect(find.byType(IntegralForm));
      final rules = tester.getRect(find.byType(RuleList));

      expect(form.bottom, lessThan(rules.top));
      expect(form.width, rules.width);
    });

    testWidgets('has one column that starts from the input on phones', (
      tester,
    ) async {
      await pumpView(tester, phoneSize);
      final tops = [IntegralForm, IntegralResult, IntegralGraph, RuleList].map(
        (type) => tester.getTopLeft(find.byType(type)).dy,
      );

      expect(tops, [...tops]..sort());
    });

    testWidgets('keeps the input when the layout changes', (tester) async {
      await pumpView(tester, desktopSize);
      await integrate(tester);

      tester.setWindowSize(phoneSize);
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.controller?.text, 'x * sin(x)');
      expect(find.text('≈ 3.1415942768'), findsOneWidget);
    });

    testWidgets('follows the selected rule', (tester) async {
      await pumpView(tester, desktopSize);
      await integrate(tester);
      expect(find.text('≈ 3.1415942768'), findsOneWidget);

      await tester.tap(find.text(tester.l10n.integralAdaptiveRule).first);
      await tester.pumpAndSettle();
      expect(find.text('≈ 3.1415926536'), findsOneWidget);
    });

    testWidgets('warns until a reliable rule is selected', (tester) async {
      await pumpView(tester, desktopSize);
      await integrate(tester, function: 'sin(x)^2', upper: '100');
      expect(find.byType(SolvoFeedback), findsOneWidget);

      await tester.tap(find.text(tester.l10n.integralAdaptiveRule).first);
      await tester.pumpAndSettle();
      expect(find.byType(SolvoFeedback), findsNothing);
    });

    testWidgets('removes the results when the slider moves, until the next '
        'calculation', (tester) async {
      await pumpView(tester, desktopSize);
      await integrate(tester);

      await tester.tap(find.byType(Slider));
      await tester.pumpAndSettle();

      final slider = tester.widget<IntervalsSlider>(
        find.byType(IntervalsSlider),
      );
      expect(slider.intervals, isNot(32));
      expect(find.byType(RuleTable), findsNothing);
      expect(find.text(tester.l10n.integralEmptyMessage), findsOneWidget);
      expect(
        tester.widget<EquationsGraph>(find.byType(EquationsGraph)).functions,
        isEmpty,
      );
    });

    testWidgets('removes the results after an edit', (tester) async {
      await pumpView(tester, desktopSize);
      await integrate(tester);

      await tester.enterText(find.byType(TextField).first, 'x');
      await tester.pumpAndSettle();

      expect(find.byType(RuleTable), findsNothing);
      expect(
        tester.widget<EquationsGraph>(find.byType(EquationsGraph)).functions,
        isEmpty,
      );
    });

    testWidgets('shows what is not valid', (tester) async {
      await pumpView(tester, phoneSize);
      await integrate(tester, function: 'foo(', upper: '');

      expect(find.text(tester.l10n.integralInvalidFunction), findsOneWidget);
      expect(find.text(tester.l10n.integralInvalidBound), findsOneWidget);
    });

    testWidgets('does not overflow with a warning on any window', (
      tester,
    ) async {
      for (final size in const [
        Size(320, 480),
        Size(600, 400),
        Size(1200, 500),
      ]) {
        await pumpView(tester, size);
        await integrate(tester, function: '1/x', lower: '-1', upper: '1');

        expect(find.byType(SolvoFeedback), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Starts the next iteration with a new bloc.
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  });
}
