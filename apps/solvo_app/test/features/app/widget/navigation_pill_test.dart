import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_ui/solvo_ui.dart';

import '../../../utils/test_material_app.dart';

void main() {
  const colors = SolvoColors.light();

  Future<void> pumpPill(
    WidgetTester tester, {
    required bool selected,
    VoidCallback? onTap,
  }) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: Center(
          child: NavigationPill(
            icon: SolvoIcons.plot,
            label: 'Plot',
            selected: selected,
            onTap: onTap ?? () {},
          ),
        ),
      ),
    );
  }

  Color? pillColor(WidgetTester tester) {
    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(NavigationPill),
        matching: find.byType(Container),
      ),
    );

    return (container.decoration! as BoxDecoration).color;
  }

  group('NavigationPill', () {
    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await pumpPill(tester, selected: false, onTap: () => taps++);

      await tester.tap(find.text('Plot'));

      expect(taps, 1);
    });

    testWidgets('is dark only when selected', (tester) async {
      await pumpPill(tester, selected: true);
      expect(pillColor(tester), colors.inverseSurface);

      await pumpPill(tester, selected: false);
      expect(pillColor(tester), isNull);
    });

    testWidgets('describes its state to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPill(tester, selected: true);

      expect(
        tester.getSemantics(find.byType(NavigationPill)),
        isSemantics(
          label: 'Plot',
          isButton: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      handle.dispose();
    });
  });
}
