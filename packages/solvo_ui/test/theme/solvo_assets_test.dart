import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_ui/src/theme/solvo_assets.dart';

const _assets = 'packages/solvo_ui/assets/svg';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SolvoIcons', () {
    test('contains exactly the expected values', () {
      expect(
        SolvoIcons.values,
        [
          SolvoIcons.logo,
          SolvoIcons.home,
          SolvoIcons.polynomial,
          SolvoIcons.nonlinear,
          SolvoIcons.system,
          SolvoIcons.plot,
          SolvoIcons.matrix,
          SolvoIcons.integral,
          SolvoIcons.history,
          SolvoIcons.settings,
        ],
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

      testWidgets('paints line icons in the given color', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: SolvoIcons.plot.toWidget(color: Colors.red)),
          ),
        );

        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));

        expect(
          svg.colorFilter,
          const ColorFilter.mode(Colors.red, BlendMode.srcIn),
        );
      });

      testWidgets('paints line icons in the ambient color by default', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: IconTheme(
              data: const IconThemeData(color: Colors.green),
              child: SolvoIcons.plot.toWidget(),
            ),
          ),
        );

        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));

        expect(
          svg.colorFilter,
          const ColorFilter.mode(Colors.green, BlendMode.srcIn),
        );
      });

      testWidgets('keeps the colors of the logo', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: SolvoIcons.logo.toWidget(color: Colors.red)),
          ),
        );

        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));

        expect(svg.colorFilter, isNull);
      });

      test('every icon has an asset', () {
        for (final icon in SolvoIcons.values) {
          expect(rootBundle.load('$_assets/${icon.name}.svg'), completes);
        }
      });
    });
  });
}
