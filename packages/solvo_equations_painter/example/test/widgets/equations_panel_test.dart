import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_equations_painter_example/src/widgets/equations_panel.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  final square = EquationPreset.all.firstWhere(
    (preset) => preset.label == 'x^2',
  );
  final sine = EquationPreset.all.firstWhere(
    (preset) => preset.label == 'sin(x)',
  );
  final cosine = EquationPreset.all.firstWhere(
    (preset) => preset.label == 'cos(x)',
  );

  late List<EquationPreset> added;
  late List<PlottedEquation> removed;
  late List<bool> showPointsChanges;
  late int doneCount;

  setUp(() {
    added = [];
    removed = [];
    showPointsChanges = [];
    doneCount = 0;
  });

  Future<void> pumpPanel(
    WidgetTester tester, {
    List<PlottedEquation> equations = const [],
    List<EquationPreset> available = const [],
    bool showPoints = true,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: EquationsPanel(
              equations: equations,
              available: available,
              onAdd: added.add,
              onRemove: removed.add,
              showPoints: showPoints,
              onShowPointsChanged: showPointsChanges.add,
              onDone: () => doneCount++,
            ),
          ),
        ),
      ),
    );
  }

  group('EquationsPanel', () {
    testWidgets('lists every plotted equation', (tester) async {
      await pumpPanel(
        tester,
        equations: [
          PlottedEquation(preset: square, colorIndex: 0),
          PlottedEquation(preset: cosine, colorIndex: 0),
        ],
      );

      expect(find.text('y = x^2'), findsOneWidget);
      expect(find.text('y = cos(x)'), findsOneWidget);
      expect(find.text('No equations selected.'), findsNothing);
    });

    testWidgets('shows a hint when nothing is plotted', (tester) async {
      await pumpPanel(tester);

      expect(find.text('No equations selected.'), findsOneWidget);
    });

    testWidgets('reports the equation whose remove button is tapped', (
      tester,
    ) async {
      final equation = PlottedEquation(preset: square, colorIndex: 0);
      await pumpPanel(tester, equations: [equation]);

      await tester.tap(find.byTooltip('Remove x^2'));

      expect(removed, [equation]);
      expect(added, isEmpty);
    });

    testWidgets('the add button lists the available presets', (tester) async {
      await pumpPanel(tester, available: [sine, cosine]);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('y = sin(x)'), findsOneWidget);
      expect(find.text('y = cos(x)'), findsOneWidget);
      expect(find.text('y = x^2'), findsNothing);
    });

    testWidgets('picking a preset reports it and closes the menu', (
      tester,
    ) async {
      await pumpPanel(tester, available: [sine]);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('y = sin(x)'));
      await tester.pumpAndSettle();

      expect(added, [sine]);
      expect(find.text('y = sin(x)'), findsNothing);
    });

    testWidgets('tapping the add button again closes the menu', (
      tester,
    ) async {
      await pumpPanel(tester, available: [sine]);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('y = sin(x)'), findsNothing);
      expect(added, isEmpty);
    });

    testWidgets('the points toggle shows whether points are visible', (
      tester,
    ) async {
      await pumpPanel(tester, showPoints: false);

      expect(find.text('Show points'), findsOneWidget);
      expect(tester.widget<SolvoToggle>(find.byType(SolvoToggle)).value, false);
    });

    testWidgets('flipping the points toggle reports the new value', (
      tester,
    ) async {
      await pumpPanel(tester);

      await tester.tap(find.byType(SolvoToggle));

      expect(showPointsChanges, [false]);
    });

    testWidgets('disables adding when no preset is left', (tester) async {
      await pumpPanel(tester);

      final button = tester.widget<SolvoButton>(
        find.widgetWithText(SolvoButton, 'Add'),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('the done button reports the tap', (tester) async {
      await pumpPanel(tester);

      await tester.tap(find.text('Done'));

      expect(doneCount, 1);
    });

    testWidgets('a full list scrolls and explains the limit', (tester) async {
      await pumpPanel(
        tester,
        equations: EquationPreset.all
            .take(PlottedEquation.maxCount)
            .indexed
            .map((entry) => PlottedEquation(preset: entry.$2, colorIndex: 0))
            .toList(),
      );

      expect(find.text('You can plot up to 8 equations.'), findsOneWidget);
      expect(
        tester.getSize(find.byType(EquationsPanel)).height,
        600 * EquationsPanel.maxHeightFraction,
      );

      await tester.ensureVisible(find.byType(SolvoToggle));
      await tester.tap(find.byType(SolvoToggle));

      expect(showPointsChanges, [false]);
    });

    testWidgets('show opens the panel above the page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: const SolvoTheme().toThemeData(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => EquationsPanel.show(
                  context,
                  builder: (_) => const Text('panel'),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('panel'), findsOneWidget);

      await tester.tapAt(const Offset(400, 100));
      await tester.pumpAndSettle();

      expect(find.text('panel'), findsNothing);
    });
  });
}
