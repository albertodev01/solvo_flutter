import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  late List<(int, bool)> changes;

  setUp(() => changes = []);

  Future<void> pumpSelector(
    WidgetTester tester, {
    int degree = 3,
    bool isAnyDegree = false,
    bool isWide = true,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: DegreeSelector(
            degree: degree,
            isAnyDegree: isAnyDegree,
            isWide: isWide,
            onChanged: (degree, {required isAnyDegree}) {
              changes.add((degree, isAnyDegree));
            },
          ),
        ),
      ),
    );
  }

  IconButton button(WidgetTester tester, String tooltip) {
    return tester.widget(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );
  }

  group('DegreeSelector', () {
    testWidgets('chooses a degree by its name', (tester) async {
      for (final isWide in [true, false]) {
        changes.clear();
        await pumpSelector(tester, isWide: isWide);

        await tester.tap(find.text(tester.l10n.polynomialLinear));
        await tester.tap(find.text(tester.l10n.polynomialQuadratic));
        await tester.tap(find.text(tester.l10n.polynomialQuartic));

        expect(changes, [(1, false), (2, false), (4, false)]);
        expect(find.byTooltip('Raise the degree'), findsNothing);
      }
    });

    testWidgets('keeps the degree with the last option', (tester) async {
      await pumpSelector(tester);

      await tester.tap(find.text(tester.l10n.polynomialAnyDegree));

      expect(changes, [(3, true)]);
    });

    testWidgets('selects the last option even if the degree has a name', (
      tester,
    ) async {
      await pumpSelector(tester, isAnyDegree: true, isWide: false);

      final selected = tester
          .widgetList<SolvoChip>(find.byType(SolvoChip))
          .where((chip) => chip.selected ?? false);
      expect(selected.single.label, tester.l10n.polynomialAnyDegree);
    });

    testWidgets('changes the degree by one', (tester) async {
      await pumpSelector(tester, degree: 7, isAnyDegree: true);
      expect(find.text('7'), findsOneWidget);

      await tester.tap(find.byTooltip(tester.l10n.polynomialLowerDegreeAction));
      await tester.tap(find.byTooltip(tester.l10n.polynomialRaiseDegreeAction));

      expect(changes, [(6, true), (8, true)]);
    });

    testWidgets('stops at the lowest and at the highest degree', (
      tester,
    ) async {
      final lower = tester.l10n.polynomialLowerDegreeAction;
      final raise = tester.l10n.polynomialRaiseDegreeAction;

      await pumpSelector(tester, degree: 1, isAnyDegree: true);
      expect(button(tester, lower).onPressed, isNull);
      expect(button(tester, raise).onPressed, isNotNull);

      await pumpSelector(tester, degree: 8, isAnyDegree: true);
      expect(button(tester, lower).onPressed, isNotNull);
      expect(button(tester, raise).onPressed, isNull);
    });
  });
}
