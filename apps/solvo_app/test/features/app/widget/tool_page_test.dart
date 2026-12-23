import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    AppDestination destination,
    Size size,
  ) {
    tester.setWindowSize(size);

    return tester.pumpWidget(
      TestMaterialApp(
        child: ToolPage(destination: destination, child: const Text('child')),
      ),
    );
  }

  group('ToolPage', () {
    testWidgets('shows the group and the title above the child', (
      tester,
    ) async {
      await pumpPage(tester, AppDestination.polynomial, desktopSize);

      expect(find.text('SOLVE'), findsOneWidget);
      expect(find.text(tester.l10n.polynomialTitle), findsOneWidget);
      expect(find.text('child'), findsOneWidget);
    });

    testWidgets('shows only the title on phones', (tester) async {
      await pumpPage(tester, AppDestination.integral, phoneSize);

      expect(find.byType(Eyebrow), findsNothing);
      expect(find.text(tester.l10n.integralTitle), findsOneWidget);
    });

    testWidgets('leaves the title of solvers to the shell on phones', (
      tester,
    ) async {
      await pumpPage(tester, AppDestination.polynomial, phoneSize);

      expect(find.text(tester.l10n.polynomialTitle), findsNothing);
      expect(find.text('child'), findsOneWidget);
    });
  });
}
