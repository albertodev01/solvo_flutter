// A constant would never run the constructor, which coverage counts.
// ignore_for_file: prefer_const_constructors

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/result/result.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/polynomials.dart';
import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

class _MockPolynomialBloc extends MockBloc<PolynomialEvent, PolynomialState>
    implements PolynomialBloc;

void main() {
  Future<void> pumpView(
    WidgetTester tester, {
    List<String>? coefficients,
    Size size = desktopSize,
    Locale locale = const Locale('en'),
  }) async {
    tester.setWindowSize(size);
    // Starts with a new bloc every time.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      TestMaterialApp(
        locale: locale,
        child: PolynomialView(
          parameters: {
            if (coefficients != null) 'c': coefficients.join(';'),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Rect rectOf(WidgetTester tester, Type type) {
    return tester.getRect(find.byType(type));
  }

  group('PolynomialView', () {
    testWidgets('solves what the user types', (tester) async {
      await pumpView(tester);
      expect(find.byType(EmptyResult), findsOneWidget);
      expect(find.text('ax² + bx + c = 0'), findsOneWidget);

      for (final (index, text) in ['1', '', '-4'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }
      await tap(tester, find.text(tester.l10n.polynomialSubmitAction));

      expect(find.text('x² - 4 = 0'), findsOneWidget);
      expect(find.text('x₁ = -2'), findsOneWidget);
      expect(find.text('x₂ = 2'), findsOneWidget);
    });

    testWidgets('opens the equation of its parameters', (tester) async {
      await pumpView(tester, coefficients: longEquation);

      expect(find.byType(SolvoCompactTextField), findsNWidgets(8));
      expect(find.text('7'), findsOneWidget);
      expect(find.text('3 real, 4 complex'), findsOneWidget);
    });

    testWidgets('removes the results after an edit', (tester) async {
      await pumpView(tester, coefficients: ['1', '0', '-4']);

      await tester.enterText(find.byType(TextField).first, '2');
      await tester.pumpAndSettle();

      expect(find.byType(EmptyResult), findsOneWidget);
      expect(
        tester.widget<PolynomialGraph>(find.byType(PolynomialGraph)).plot,
        isNull,
      );
    });

    testWidgets('only builds the sections that change', (tester) async {
      Widget widgetOf(Type type) => tester.widget(find.byType(type));

      await pumpView(tester);
      final emptyResult = widgetOf(PolynomialResult);
      final emptyGraph = widgetOf(PolynomialGraph);
      for (final (index, text) in ['1', '', '-4'].indexed) {
        await tester.enterText(find.byType(TextField).at(index), text);
      }
      await tester.pumpAndSettle();
      expect(widgetOf(PolynomialResult), same(emptyResult));
      expect(widgetOf(PolynomialGraph), same(emptyGraph));

      final form = widgetOf(PolynomialForm);
      await tap(tester, find.text(tester.l10n.polynomialSubmitAction));
      expect(find.text('x₂ = 2'), findsOneWidget);
      expect(widgetOf(PolynomialForm), same(form));
    });

    testWidgets('clears everything when the degree changes', (tester) async {
      await pumpView(tester, coefficients: longEquation);

      await tap(
        tester,
        find.byTooltip(tester.l10n.polynomialLowerDegreeAction),
      );

      final texts = tester
          .widgetList<TextField>(find.byType(TextField))
          .map((field) => field.controller?.text);
      expect(texts, List.filled(7, ''));
      expect(find.byType(EmptyResult), findsOneWidget);
      expect(
        tester.widget<PolynomialGraph>(find.byType(PolynomialGraph)).plot,
        isNull,
      );
    });

    testWidgets('says why there is no graph', (tester) async {
      await pumpView(tester, coefficients: ['1', '-3i', '-2']);

      expect(find.text('x₁ = 2i'), findsOneWidget);
      expect(find.byType(PolynomialGraph), findsNothing);
      expect(find.text(tester.l10n.polynomialGraphMissing), findsOneWidget);
    });

    testWidgets('has the results beside the input on desktops, as tall as '
        'the input', (tester) async {
      await pumpView(tester, coefficients: longEquation);
      final form = rectOf(tester, PolynomialForm);
      final result = rectOf(tester, PolynomialResult);
      final graph = rectOf(tester, PolynomialGraph);

      expect(form.right, lessThan(result.left));
      expect(result.height, form.height);
      expect(form.bottom, lessThan(graph.top));
      expect(graph.height, graph.width / 2);

      await tap(tester, find.text(tester.l10n.polynomialClearAction));
      expect(find.byType(EmptyResult), findsOneWidget);
      expect(
        rectOf(tester, PolynomialResult).height,
        rectOf(tester, PolynomialForm).height,
      );
    });

    testWidgets('has everything in one column on phones', (tester) async {
      await pumpView(tester, coefficients: longEquation, size: phoneSize);
      final tops = [
        PolynomialForm,
        PolynomialResult,
        PolynomialGraph,
      ].map((type) => rectOf(tester, type).top);

      expect(tops, [...tops]..sort());
      expect(find.byType(ScrollPanel), findsNothing);
      expect(find.byType(SolvoChip), findsNWidgets(5));
      expect(rectOf(tester, PolynomialGraph).height, 300);
    });

    testWidgets('does not overflow on any window, in any language', (
      tester,
    ) async {
      for (final languageCode in ['en', 'it']) {
        for (final size in const [
          Size(320, 480),
          Size(600, 400),
          tabletSize,
          Size(1050, 700),
          Size(1920, 1080),
        ]) {
          for (final coefficients in [
            longEquation,
            ['1e40', '1.23456789+3i', 'a'],
          ]) {
            await pumpView(
              tester,
              coefficients: coefficients,
              size: size,
              locale: Locale(languageCode),
            );

            expect(tester.takeException(), isNull, reason: '$size');
          }
        }
      }
    });
  });

  group('PolynomialViewWidget', () {
    late PolynomialBloc bloc;

    setUp(() {
      bloc = _MockPolynomialBloc();
      when(() => bloc.state).thenReturn(const PolynomialState());
    });

    testWidgets('adds an event for each action', (tester) async {
      tester.setWindowSize(desktopSize);
      await tester.pumpWidget(
        TestMaterialApp(
          child: BlocProvider.value(
            value: bloc,
            child: PolynomialViewWidget(),
          ),
        ),
      );

      await tap(tester, find.text(tester.l10n.polynomialAnyDegree));
      await tester.enterText(find.byType(TextField).at(1), '5');
      await tap(tester, find.text(tester.l10n.polynomialClearAction));
      await tap(tester, find.text(tester.l10n.polynomialSubmitAction));

      verifyInOrder([
        () => bloc.add(
          const PolynomialDegreeChanged(degree: 2, isAnyDegree: true),
        ),
        () => bloc.add(const PolynomialCoefficientEdited(power: 1, text: '5')),
        () => bloc.add(const PolynomialCleared()),
        () => bloc.add(const PolynomialSubmitted()),
      ]);
    });
  });
}
