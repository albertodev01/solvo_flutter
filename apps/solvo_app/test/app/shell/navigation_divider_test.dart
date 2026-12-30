import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/app/shell/navigation_divider.dart';

import '../../utils/test_material_app.dart';

void main() {
  group('NavigationDivider', () {
    testWidgets('is a thin line that does not reach the edges', (tester) async {
      await tester.pumpWidget(
        // A constant would never run the constructor, which coverage counts.
        // ignore: prefer_const_constructors
        TestMaterialApp(child: NavigationDivider()),
      );

      final available = tester.getRect(find.byType(NavigationDivider));
      final line = tester.getRect(find.byType(Divider));
      expect(line.height, 1);
      expect(line.left, available.left + 16);
      expect(line.right, available.right - 16);
    });
  });
}
