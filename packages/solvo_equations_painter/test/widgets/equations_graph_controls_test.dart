import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/widgets/widgets.dart';

void main() {
  Future<void> pumpControls(
    WidgetTester tester,
    EquationsGraphControls controls,
  ) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(alignment: Alignment.bottomCenter, child: controls),
        ),
      ),
    );
  }

  group('EquationsGraphTooltips', () {
    test('supports value equality', () {
      const names = ['a', 'b', 'c'];
      final tooltips = names
          .map(
            (name) => EquationsGraphTooltips(
              reset: name,
              zoomIn: name,
              zoomOut: name,
            ),
          )
          .toList();

      expect(tooltips.first.props, ['a', 'a', 'a']);
      expect(tooltips.first, isNot(tooltips.last));
      expect(
        tooltips.first,
        EquationsGraphTooltips(
          reset: names.first,
          zoomIn: names.first,
          zoomOut: names.first,
        ),
      );
    });
  });

  group('EquationsGraphControls', () {
    testWidgets('calls back when each button is pressed', (tester) async {
      final pressed = <String>[];
      await pumpControls(
        tester,
        EquationsGraphControls(
          onZoomIn: () => pressed.add('in'),
          onZoomOut: () => pressed.add('out'),
          onReset: () => pressed.add('reset'),
        ),
      );

      await tester.tap(find.byTooltip('Zoom in'));
      await tester.tap(find.byTooltip('Zoom out'));
      await tester.tap(find.byTooltip('Reset view'));

      expect(pressed, ['in', 'out', 'reset']);
    });

    testWidgets('uses the given names for the buttons', (tester) async {
      await pumpControls(
        tester,
        EquationsGraphControls(
          onZoomIn: () {},
          onZoomOut: () {},
          onReset: () {},
          tooltips: const EquationsGraphTooltips(
            reset: 'Reimposta',
            zoomIn: 'Ingrandisci',
            zoomOut: 'Riduci',
          ),
        ),
      );

      expect(find.byTooltip('Reimposta'), findsOneWidget);
      expect(find.byTooltip('Ingrandisci'), findsOneWidget);
      expect(find.byTooltip('Riduci'), findsOneWidget);
    });

    testWidgets('shows the reset button on the left', (tester) async {
      await pumpControls(
        tester,
        EquationsGraphControls(onZoomIn: () {}, onReset: () {}),
      );

      expect(
        tester.getCenter(find.byIcon(Icons.center_focus_strong)).dx,
        lessThan(tester.getCenter(find.byIcon(Icons.add)).dx),
      );
    });

    testWidgets('hides buttons without a callback', (tester) async {
      await pumpControls(tester, const EquationsGraphControls());

      expect(find.byType(IconButton), findsNothing);
    });
  });
}
