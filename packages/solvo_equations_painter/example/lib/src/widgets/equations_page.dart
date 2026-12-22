import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_equations_painter_example/src/widgets/equations_panel.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template equations_page}
/// The only screen of the example: the [EquationsPanel] on the left and the
/// [EquationsGraph] that plots its equations, and their notable points, on
/// the right.
/// {@endtemplate}
class EquationsPage extends StatefulWidget {
  /// {@macro equations_page}
  const new({required this.themeMode, super.key});

  /// The [ThemeMode] configuration.
  final ValueNotifier<ThemeMode> themeMode;

  /// The width of the [EquationsPanel].
  static const panelWidth = 280.0;

  /// The equations on the graph when the page opens.
  static final List<EquationPreset> initialEquations = [
    EquationPreset.all.firstWhere((preset) => preset.label == 'x^2'),
    EquationPreset.all.firstWhere((preset) => preset.label == 'cos(x)'),
  ];

  /// The colors new curves are drawn in, tried in order.
  ///
  /// They come from the theme's color roles so the curves match the rest of
  /// the design system.
  static List<Color> curveColorsOf(SolvoColors colors) {
    return [
      colors.accent,
      colors.primary,
      colors.success,
      colors.warning,
      colors.error,
      colors.secondary,
    ];
  }

  @override
  State<EquationsPage> createState() => _EquationsPageState();
}

class _EquationsPageState extends State<EquationsPage> {
  final _equations = <PlottedEquation>[];
  var _seeded = false;
  var _showPoints = true;

  List<EquationPreset> get _available {
    final plotted = _equations.map((equation) => equation.preset).toSet();

    return EquationPreset.all
        .where((preset) => !plotted.contains(preset))
        .toList();
  }

  /// The first curve color no plotted equation uses, so that curves on the
  /// graph stay distinguishable. Once every color is taken, they repeat.
  Color _nextColor() {
    final palette = EquationsPage.curveColorsOf(context.colors);
    final used = _equations.map((equation) => equation.color).toSet();

    for (final color in palette) {
      if (!used.contains(color)) {
        return color;
      }
    }

    return palette[_equations.length % palette.length];
  }

  void _add(EquationPreset preset) {
    setState(() {
      _equations.add(
        PlottedEquation(
          preset: preset,
          color: _nextColor(),
        ),
      );
    });
  }

  void _setShowPoints(bool value) {
    setState(() => _showPoints = value);
  }

  void _remove(PlottedEquation equation) {
    setState(
      () => _equations.remove(equation),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_seeded) {
      return;
    }
    _seeded = true;

    for (final preset in EquationsPage.initialEquations) {
      _equations.add(
        PlottedEquation(
          preset: preset,
          color: _nextColor(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final functions = _equations
        .map((equation) => equation.toGraphFunction())
        .toList();
    final points = _showPoints
        ? _equations.expand((equation) => equation.toGraphPoints()).toList()
        : const <GraphPoint>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('solvo_equations_painter'),
        actions: [
          _DarkModeToggle(
            themeMode: widget.themeMode,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          SolvoSpacing.s16,
          0,
          SolvoSpacing.s16,
          SolvoSpacing.s16,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            SizedBox(
              width: EquationsPage.panelWidth,
              child: EquationsPanel(
                equations: _equations,
                available: _available,
                onAdd: _add,
                onRemove: _remove,
                showPoints: _showPoints,
                onShowPointsChanged: _setShowPoints,
              ),
            ),
            Expanded(
              child: _GraphFrame(
                functions: functions,
                points: points,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The rounded, bordered area the graph is drawn in.
class _GraphFrame extends StatelessWidget {
  const new({required this.functions, required this.points});

  final List<GraphFunction> functions;
  final List<GraphPoint> points;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: SolvoBorderRadius.r16,
        border: Border.all(color: context.colors.border, width: 2),
      ),
      child: ClipRRect(
        borderRadius: SolvoBorderRadius.r16,
        child: EquationsGraph(functions: functions, points: points),
      ),
    );
  }
}

class _DarkModeToggle extends StatelessWidget {
  const new({
    required this.themeMode,
  });

  final ValueNotifier<ThemeMode> themeMode;

  void _toggleThemeMode() {
    if (themeMode.value == ThemeMode.dark) {
      themeMode.value = ThemeMode.light;
    } else {
      themeMode.value = ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        right: SolvoSpacing.s16,
      ),
      child: IconButton(
        onPressed: _toggleThemeMode,
        icon: ValueListenableBuilder<ThemeMode>(
          valueListenable: themeMode,
          builder: (context, value, _) {
            return AnimatedCrossFade(
              duration: SolvoDurations.fast,
              firstChild: const Icon(Icons.dark_mode),
              secondChild: const Icon(Icons.light_mode),
              crossFadeState: value == ThemeMode.dark
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
            );
          },
        ),
      ),
    );
  }
}
