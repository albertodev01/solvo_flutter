import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/core/layout/layout.dart';
import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    bool compact = false,
    VoidCallback? onTap,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: ToolCard(
          tool: AppDestination.polynomial,
          tint: Colors.amber,
          description: 'Description',
          compact: compact,
          onTap: onTap ?? () {},
        ),
      ),
    );
  }

  group('ToolCard', () {
    testWidgets('introduces the tool and calls onTap', (tester) async {
      var taps = 0;
      await pumpCard(tester, onTap: () => taps++);

      await tester.tap(find.text('Description'));

      expect(find.text('Polynomials'), findsOneWidget);
      expect(find.text('SOLVE'), findsOneWidget);
      expect(taps, 1);
    });

    testWidgets('has no group when compact', (tester) async {
      await pumpCard(tester, compact: true);

      expect(find.byType(Eyebrow), findsNothing);
    });
  });
}
