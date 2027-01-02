import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/widgets/widgets.dart';
import 'package:solvo_ui/solvo_ui.dart';

void main() {
  const colors = SolvoColors.light();
  const phone = Size(390, 844);
  const desktop = Size(1440, 900);
  final themeButton = find.byTooltip('Switch theme');
  late ValueNotifier<ThemeMode> themeMode;

  setUp(() => themeMode = ValueNotifier(ThemeMode.light));
  tearDown(() => themeMode.dispose());

  Future<void> pumpPage(WidgetTester tester, {Size size = phone}) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return tester.pumpWidget(
      MaterialApp(
        theme: const SolvoTheme().toThemeData(),
        home: EquationsPage(
          themeMode: themeMode,
        ),
      ),
    );
  }

  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.textContaining('Equations ('));
    await tester.pumpAndSettle();
  }

  EquationsGraph graph(WidgetTester tester) {
    return tester.widget<EquationsGraph>(find.byType(EquationsGraph));
  }

  EquationsPanel panel(WidgetTester tester) {
    return tester.widget<EquationsPanel>(find.byType(EquationsPanel));
  }

  /// The icon the theme button shows, or is fading to.
  IconData? themeIcon(WidgetTester tester) {
    final fade = tester.widget<AnimatedCrossFade>(
      find.byType(AnimatedCrossFade),
    );
    final icon = fade.crossFadeState == CrossFadeState.showFirst
        ? fade.firstChild
        : fade.secondChild;

    return (icon as Icon).icon;
  }

  group('EquationsPage', () {
    for (final size in const [phone, desktop]) {
      testWidgets('the graph fills a window of $size, also below the panel', (
        tester,
      ) async {
        await pumpPage(tester, size: size);

        expect(tester.getSize(find.byType(EquationsGraph)), size);
        expect(find.byType(EquationsPanel), findsNothing);

        await openPanel(tester);

        expect(tester.getSize(find.byType(EquationsGraph)), size);
        expect(
          tester.getBottomLeft(find.byType(EquationsPanel)).dy,
          size.height,
        );
      });
    }

    testWidgets('starts with the initial equations plotted', (tester) async {
      await pumpPage(tester);

      expect(
        graph(tester).functions.map((function) => function.evaluator),
        EquationsPage.initialEquations.map((preset) => preset.evaluator),
      );
      expect(graph(tester).functions.map((function) => function.color), [
        colors.accent,
        colors.primary,
      ]);
    });

    testWidgets('the done button closes the panel', (tester) async {
      await pumpPage(tester);
      await openPanel(tester);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.byType(EquationsPanel), findsNothing);
    });

    testWidgets('the points toggle hides and shows the points', (
      tester,
    ) async {
      await pumpPage(tester);
      await openPanel(tester);
      final points = graph(tester).points;

      expect(
        points,
        panel(tester).equations.expand(
          (equation) => equation.toGraphPoints(colors),
        ),
      );

      await tester.tap(find.byType(SolvoToggle));
      await tester.pumpAndSettle();

      expect(panel(tester).showPoints, isFalse);
      expect(graph(tester).points, isEmpty);

      await tester.tap(find.byType(SolvoToggle));
      await tester.pumpAndSettle();

      expect(graph(tester).points, points);
    });

    testWidgets('adding a preset plots it in the next free color', (
      tester,
    ) async {
      await pumpPage(tester);
      await openPanel(tester);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('y = sin(x)'));
      await tester.pumpAndSettle();

      expect(find.text('y = sin(x)'), findsOneWidget);
      expect(find.text('Equations (3)'), findsOneWidget);
      expect(graph(tester).functions, hasLength(3));
      expect(graph(tester).functions.last.color, colors.success);
    });

    testWidgets('a removed equation can be added again, in a free color', (
      tester,
    ) async {
      await pumpPage(tester);
      await openPanel(tester);
      final removed = EquationsPage.initialEquations.first;

      expect(panel(tester).available, isNot(contains(removed)));

      await tester.tap(find.byTooltip('Remove x^2'));
      await tester.pump();

      expect(find.text('y = x^2'), findsNothing);
      expect(graph(tester).functions, hasLength(1));
      expect(panel(tester).available, contains(removed));

      panel(tester).onAdd(removed);
      await tester.pump();

      expect(graph(tester).functions.last.color, colors.accent);
    });

    testWidgets('plots up to 8 equations, each in its own color', (
      tester,
    ) async {
      await pumpPage(tester);
      await openPanel(tester);

      while (panel(tester).available.isNotEmpty) {
        panel(tester).onAdd(panel(tester).available.first);
        await tester.pump();
      }

      final functions = graph(tester).functions;

      expect(functions, hasLength(8));
      expect(
        functions.map((function) => function.color).toSet(),
        hasLength(8),
      );
    });

    testWidgets('removing every equation leaves an empty graph', (
      tester,
    ) async {
      await pumpPage(tester);
      await openPanel(tester);

      await tester.tap(find.byTooltip('Remove x^2'));
      await tester.pump();
      await tester.tap(find.byTooltip('Remove cos(x)'));
      await tester.pump();

      expect(graph(tester).functions, isEmpty);
      expect(find.text('No equations selected.'), findsOneWidget);
      expect(find.text('Add equation'), findsOneWidget);
    });

    testWidgets('the theme button switches between light and dark', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(themeIcon(tester), Icons.dark_mode);

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(themeMode.value, ThemeMode.dark);
      expect(themeIcon(tester), Icons.light_mode);

      await tester.tap(themeButton);
      await tester.pumpAndSettle();

      expect(themeMode.value, ThemeMode.light);
    });
  });
}
