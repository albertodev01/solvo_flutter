import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('ComingSoonView', () {
    testWidgets('shows the title of the tool and a message', (tester) async {
      await tester.pumpWidget(
        const TestMaterialApp(
          child: ComingSoonView(destination: AppDestination.matrix),
        ),
      );

      expect(find.text(tester.l10n.matrixTitle), findsOneWidget);
      expect(find.text(tester.l10n.comingSoonTitle), findsOneWidget);
      expect(find.text(tester.l10n.comingSoonMessage), findsOneWidget);
    });
  });
}
