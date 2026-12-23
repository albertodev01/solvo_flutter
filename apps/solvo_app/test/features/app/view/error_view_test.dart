import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/tester_extension.dart';

void main() {
  group('ErrorView', () {
    testWidgets('explains the problem and leads to the home page', (
      tester,
    ) async {
      await tester.pumpSolvoApp(location: '/unknown');

      expect(find.text(tester.l10n.errorPageTitle), findsOneWidget);
      expect(find.text(tester.l10n.errorPageMessage), findsOneWidget);

      await tester.tap(find.text(tester.l10n.errorPageAction));
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
    });
  });
}
