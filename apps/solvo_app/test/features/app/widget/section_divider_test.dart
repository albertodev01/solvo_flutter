import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';

void main() {
  group('SectionDivider', () {
    testWidgets('is a line with the color of the borders', (tester) async {
      await tester.pumpWidget(
        // A constant would never run the constructor, which coverage counts.
        // ignore: prefer_const_constructors
        TestMaterialApp(child: SectionDivider()),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.color, const SolvoColors.light().border);
      expect(divider.thickness, 2);
      expect(tester.getSize(find.byType(SectionDivider)).height, 2);
    });
  });
}
