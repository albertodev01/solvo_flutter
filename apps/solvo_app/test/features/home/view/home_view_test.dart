import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_app/features/home/home.dart';

import '../../../utils/test_material_app.dart';
import '../../../utils/tester_extension.dart';

void main() {
  group('HomeView', () {
    testWidgets('reports the tool of the tapped card', (tester) async {
      final selections = <AppDestination>[];
      tester.setWindowSize(desktopSize);
      await tester.pumpWidget(
        TestMaterialApp(child: HomeView(onToolSelected: selections.add)),
      );

      await tester.tap(find.text(tester.l10n.destinationMatrix));

      expect(selections, [AppDestination.matrix]);
    });

    testWidgets('has a heading above the cards, except on phones', (
      tester,
    ) async {
      for (final size in [tabletSize, phoneSize]) {
        tester.setWindowSize(size);
        await tester.pumpWidget(
          TestMaterialApp(child: HomeView(onToolSelected: (_) {})),
        );

        expect(
          find.text(tester.l10n.homeToolsTitle),
          size == phoneSize ? findsNothing : findsOneWidget,
        );
      }
    });

    testWidgets('fits on small phones with large text, in any language', (
      tester,
    ) async {
      tester.setWindowSize(const Size(320, 568));

      for (final languageCode in ['en', 'it']) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              textScaler: TextScaler.linear(1.5),
            ),
            child: TestMaterialApp(
              locale: Locale(languageCode),
              child: HomeView(onToolSelected: (_) {}),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });
}
