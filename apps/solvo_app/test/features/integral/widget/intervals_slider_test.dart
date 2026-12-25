import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<List<int>> pumpSlider(WidgetTester tester) async {
    final changes = <int>[];
    await tester.pumpWidget(
      TestMaterialApp(
        child: IntervalsSlider(intervals: 32, onChanged: changes.add),
      ),
    );

    return changes;
  }

  group('IntervalsSlider', () {
    testWidgets('shows the number of intervals', (tester) async {
      await pumpSlider(tester);

      expect(find.text(tester.l10n.integralIntervalsLabel), findsOneWidget);
      expect(find.text('32'), findsOneWidget);
    });

    testWidgets('announces its name and its value', (tester) async {
      await pumpSlider(tester);

      final semantics = tester
          .getSemantics(find.byType(IntervalsSlider))
          .getSemanticsData();
      expect(semantics.label, tester.l10n.integralIntervalsLabel);
      expect(semantics.value, '32');
    });

    testWidgets('reports only even numbers between the limits', (tester) async {
      final changes = await pumpSlider(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(Slider)),
      );
      for (var i = 0; i < 50; i++) {
        await gesture.moveBy(const Offset(-9, 0));
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(changes, isNotEmpty);
      expect(changes.every((value) => value.isEven), isTrue);
      expect(changes.last, IntegralState.minIntervals);
    });

    testWidgets('ends at the largest number', (tester) async {
      final changes = await pumpSlider(tester);

      await tester.tapAt(
        tester.getRect(find.byType(Slider)).centerRight - const Offset(1, 0),
      );
      await tester.pumpAndSettle();

      expect(changes.last, IntegralState.maxIntervals);
    });
  });
}
