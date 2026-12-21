import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_equations_painter_example/src/widgets/equations_panel.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  const color = Color(0xFF112233);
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

  setUp(() {
    added = [];
    removed = [];
  });

  Future<void> pumpPanel(
    WidgetTester tester, {
    List<PlottedEquation> equations = const [],
    List<EquationPreset> available = const [],
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: Scaffold(
          body: SizedBox(
            width: 280,
            child: EquationsPanel(
              equations: equations,
              available: available,
              onAdd: added.add,
              onRemove: removed.add,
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
          PlottedEquation(preset: square, color: color),
          PlottedEquation(preset: cosine, color: color),
        ],
      );

      expect(find.text('y = x^2'), findsOneWidget);
      expect(find.text('y = cos(x)'), findsOneWidget);
      expect(find.textContaining('No equations yet'), findsNothing);
    });

    testWidgets('shows a hint when nothing is plotted', (tester) async {
      await pumpPanel(tester);

      expect(find.textContaining('No equations yet'), findsOneWidget);
    });

    testWidgets('reports the equation whose remove button is tapped', (
      tester,
    ) async {
      final equation = PlottedEquation(preset: square, color: color);
      await pumpPanel(tester, equations: [equation]);

      await tester.tap(find.byTooltip('Remove x^2'));

      expect(removed, [equation]);
      expect(added, isEmpty);
    });

    testWidgets('the add button lists the available presets', (tester) async {
      await pumpPanel(tester, available: [sine, cosine]);

      await tester.tap(find.text('Add equation'));
      await tester.pumpAndSettle();

      expect(find.text('y = sin(x)'), findsOneWidget);
      expect(find.text('y = cos(x)'), findsOneWidget);
      expect(find.text('y = x^2'), findsNothing);
    });

    testWidgets('picking a preset reports it and closes the menu', (
      tester,
    ) async {
      await pumpPanel(tester, available: [sine]);

      await tester.tap(find.text('Add equation'));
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

      await tester.tap(find.text('Add equation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add equation'));
      await tester.pumpAndSettle();

      expect(find.text('y = sin(x)'), findsNothing);
      expect(added, isEmpty);
    });

    testWidgets('disables adding when no preset is left', (tester) async {
      await pumpPanel(tester);

      final button = tester.widget<SolvoButton>(find.byType(SolvoButton));

      expect(button.onPressed, isNull);
    });
  });
}
