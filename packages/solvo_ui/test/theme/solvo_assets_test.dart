import 'package:flutter_svg/svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/theme/solvo_assets.dart';

void main() {
  group('SolvoIcons', () {
    test('contains exactly the expected values', () {
      expect(
        SolvoIcons.values,
        [SolvoIcons.logo],
      );
    });

    group('toWidget', () {
      testWidgets('renders an SvgPicture with the default 16x16 size', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: SolvoIcons.logo.toWidget()),
          ),
        );

        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));

        expect(svg.width, 16);
        expect(svg.height, 16);
      });

      testWidgets('respects a custom size', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SolvoIcons.logo.toWidget(size: const Size(32, 48)),
            ),
          ),
        );

        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));

        expect(svg.width, 32);
        expect(svg.height, 48);
      });
    });
  });
}
