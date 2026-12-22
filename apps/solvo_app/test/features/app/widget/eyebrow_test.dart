import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';

void main() {
  group('Eyebrow', () {
    testWidgets('shows capitals but is read in its normal case', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(const TestMaterialApp(child: Eyebrow('Solve')));

      expect(find.text('SOLVE'), findsOneWidget);
      expect(find.bySemanticsLabel('Solve'), findsOneWidget);

      handle.dispose();
    });
  });
}
