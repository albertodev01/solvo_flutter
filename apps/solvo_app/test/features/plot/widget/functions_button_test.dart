import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/plot/plot.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<List<void>> pumpButton(WidgetTester tester, int count) async {
    final taps = <void>[];
    await tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: FunctionsButton(count: count, onPressed: () => taps.add(null)),
        ),
      ),
    );

    return taps;
  }

  group('FunctionsButton', () {
    testWidgets('offers to add the first function', (tester) async {
      final taps = await pumpButton(tester, 0);

      await tester.tap(find.text(tester.l10n.plotAddAction));

      expect(taps, hasLength(1));
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('has the number of functions', (tester) async {
      final taps = await pumpButton(tester, 8);

      await tester.tap(find.text('Functions (8)'));

      expect(taps, hasLength(1));
      expect(find.byIcon(Icons.add), findsNothing);
    });
  });
}
