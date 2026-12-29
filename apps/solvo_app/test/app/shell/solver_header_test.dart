import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_app/core/navigation/navigation.dart';

import '../../utils/test_material_app.dart';
import '../../utils/tester_extension.dart';

void main() {
  group('SolverHeader', () {
    testWidgets('reports the solver of the tapped tab', (tester) async {
      final selections = <AppDestination>[];
      await tester.pumpWidget(
        TestMaterialApp(
          child: SolverHeader(
            selected: AppDestination.polynomial,
            onSelected: selections.add,
          ),
        ),
      );

      await tester.tap(find.text(tester.l10n.solverTabNonlinear));
      await tester.tap(find.text(tester.l10n.solverTabSystem));

      expect(find.text(tester.l10n.groupSolve), findsOneWidget);
      expect(selections, [AppDestination.nonlinear, AppDestination.system]);
    });
  });
}
