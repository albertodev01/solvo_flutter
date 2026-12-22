import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  const colors = SolvoColors.light();
  final palette = EquationsPage.curveColorsOf(colors);
  late ValueNotifier<ThemeMode> themeMode;

  setUp(() => themeMode = ValueNotifier(ThemeMode.light));
  tearDown(() => themeMode.dispose());

  // The equations panel has icon buttons too, so look only in the app bar.
  final themeButton = find.descendant(
    of: find.byType(AppBar),
    matching: find.byType(IconButton),
  );

  Future<void> pumpPage(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: EquationsPage(
          themeMode: themeMode,
        ),
      ),
    );
  }

  List<GraphFunction> plotted(WidgetTester tester) {
    return tester.widget<EquationsGraph>(find.byType(EquationsGraph)).functions;
  }

  List<GraphPoint> marked(WidgetTester tester) {
    return tester.widget<EquationsGraph>(find.byType(EquationsGraph)).points;
  }

  EquationsPanel panel(WidgetTester tester) {
    return tester.widget<EquationsPanel>(find.byType(EquationsPanel));
  }

  /// The icon the theme button shows, or is fading to.
  IconData? themeIcon(WidgetTester tester) {
    final fade = tester.widget<AnimatedCrossFade>(
      find.descendant(
        of: themeButton,
        matching: find.byType(AnimatedCrossFade),
      ),
    );
    final icon = fade.crossFadeState == CrossFadeState.showFirst
        ? fade.firstChild
        : fade.secondChild;

    return (icon as Icon).icon;
  }

  group('EquationsPage', () {
    test('curve colors come from the theme roles', () {
      expect(palette, [
        colors.accent,
        colors.primary,
        colors.success,
        colors.warning,
        colors.error,
        colors.secondary,
      ]);
    });

    testWidgets('starts with the initial equations plotted', (tester) async {
      await pumpPage(tester);

      expect(
        panel(tester).equations.map((equation) => equation.preset),
        EquationsPage.initialEquations,
      );
      expect(plotted(tester).map((function) => function.color), [
        palette[0],
        palette[1],
      ]);
    });

    testWidgets('marks the points of every plotted equation', (tester) async {
      await pumpPage(tester);

      final expected = panel(
        tester,
      ).equations.expand((equation) => equation.toGraphPoints()).toList();

      expect(panel(tester).showPoints, isTrue);
      expect(marked(tester), isNotEmpty);
      expect(marked(tester), expected);
    });

    testWidgets('the points toggle hides and shows the points', (
      tester,
    ) async {
      await pumpPage(tester);
      final points = marked(tester);

      await tester.tap(find.byType(SolvoToggle));
      await tester.pump();

      expect(panel(tester).showPoints, isFalse);
      expect(marked(tester), isEmpty);

      await tester.tap(find.byType(SolvoToggle));
      await tester.pump();

      expect(marked(tester), points);
    });

    testWidgets('removing an equation takes its points off the graph', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byTooltip('Remove cos(x)'));
      await tester.pump();

      expect(
        marked(tester),
        PlottedEquation(
          preset: EquationsPage.initialEquations.first,
          color: palette[0],
        ).toGraphPoints(),
      );
    });

    testWidgets('only offers presets that are not plotted', (tester) async {
      await pumpPage(tester);

      expect(
        panel(tester).available,
        isNot(containsAll(EquationsPage.initialEquations)),
      );
      expect(
        panel(tester).available,
        hasLength(
          EquationPreset.all.length - EquationsPage.initialEquations.length,
        ),
      );
    });

    testWidgets('adding a preset plots it in the next free color', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.text('Add equation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('y = sin(x)'));
      await tester.pumpAndSettle();

      expect(find.text('y = sin(x)'), findsOneWidget);
      expect(plotted(tester), hasLength(3));
      expect(plotted(tester).last.color, palette[2]);
    });

    testWidgets('removing an equation takes it off the graph', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byTooltip('Remove x^2'));
      await tester.pump();

      expect(find.text('y = x^2'), findsNothing);
      expect(plotted(tester), hasLength(1));
      expect(
        panel(tester).available,
        contains(EquationsPage.initialEquations.first),
      );
    });

    testWidgets('a removed color is reused by the next equation', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byTooltip('Remove x^2'));
      await tester.pump();
      panel(tester).onAdd(panel(tester).available.first);
      await tester.pump();

      expect(plotted(tester).last.color, palette[0]);
    });

    testWidgets('colors repeat once every one is taken', (tester) async {
      await pumpPage(tester);

      while (panel(tester).available.isNotEmpty) {
        panel(tester).onAdd(panel(tester).available.first);
        await tester.pump();
      }

      final functions = plotted(tester);

      expect(functions, hasLength(EquationPreset.all.length));
      expect(functions[palette.length].color, palette[0]);
    });

    testWidgets('removing every equation leaves an empty graph', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byTooltip('Remove x^2'));
      await tester.pump();
      await tester.tap(find.byTooltip('Remove cos(x)'));
      await tester.pump();

      expect(plotted(tester), isEmpty);
      expect(find.text('No equations selected.'), findsOneWidget);
    });

    testWidgets('the theme button switches between light and dark', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(themeMode.value, ThemeMode.dark);

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(themeMode.value, ThemeMode.light);
    });

    testWidgets('the theme button shows the mode it switches to', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(themeIcon(tester), Icons.dark_mode);

      themeMode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(themeIcon(tester), Icons.light_mode);
    });
  });
}
