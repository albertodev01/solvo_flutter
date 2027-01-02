import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_equations_painter_example/src/widgets/equations_panel.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template equations_page}
/// The only screen of the example: an [EquationsGraph] that fills the window,
/// with a button that opens the [EquationsPanel] over it.
/// {@endtemplate}
class EquationsPage extends StatefulWidget {
  /// {@macro equations_page}
  const new({required this.themeMode, super.key});

  /// The [ThemeMode] configuration.
  final ValueNotifier<ThemeMode> themeMode;

  /// The equations on the graph when the page opens.
  static final List<EquationPreset> initialEquations = [
    EquationPreset.all.firstWhere((preset) => preset.label == 'x^2'),
    EquationPreset.all.firstWhere((preset) => preset.label == 'cos(x)'),
  ];

  @override
  State<EquationsPage> createState() => _EquationsPageState();
}

class _EquationsPageState extends State<EquationsPage> {
  final _showPoints = ValueNotifier<bool>(true);
  final _equations = ValueNotifier<List<PlottedEquation>>(
    EquationsPage.initialEquations.indexed.map((entry) {
      final (index, preset) = entry;
      return PlottedEquation(
        preset: preset,
        colorIndex: index,
      );
    }).toList(),
  );

  late final _changes = Listenable.merge([
    _equations,
    _showPoints,
  ]);

  /// The space on each side of the button for those of the graph.
  static const double _buttonMargin = SolvoSpacing.s64;

  /// The presets that are not plotted, or none when the graph is full.
  List<EquationPreset> get _available {
    final plotted = _equations.value.map((equation) => equation.preset).toSet();
    if (plotted.length >= PlottedEquation.maxCount) {
      return const [];
    }

    return EquationPreset.all
        .where((preset) => !plotted.contains(preset))
        .toList();
  }

  /// Plots [preset] in the first color that no other equation uses.
  void _add(EquationPreset preset) {
    final equations = _equations.value;
    final used = equations.map((equation) => equation.colorIndex).toSet();
    var colorIndex = 0;
    while (used.contains(colorIndex)) {
      colorIndex++;
    }

    _equations.value = [
      ...equations,
      PlottedEquation(preset: preset, colorIndex: colorIndex),
    ];
  }

  void _remove(PlottedEquation equation) {
    _equations.value = _equations.value
        .where((other) => other != equation)
        .toList();
  }

  void _openPanel() {
    unawaited(
      EquationsPanel.show(
        context,
        builder: (context) => ListenableBuilder(
          listenable: _changes,
          builder: (context, _) => EquationsPanel(
            equations: _equations.value,
            available: _available,
            onAdd: _add,
            onRemove: _remove,
            showPoints: _showPoints.value,
            onShowPointsChanged: (value) => _showPoints.value = value,
            onDone: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _equations.dispose();
    _showPoints.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListenableBuilder(
              listenable: _changes,
              builder: (context, _) => _Graph(
                equations: _equations.value,
                showPoints: _showPoints.value,
              ),
            ),
            Positioned(
              left: SolvoSpacing.s12,
              right: SolvoSpacing.s12,
              top: SolvoSpacing.s12,
              child: _TopBar(themeMode: widget.themeMode),
            ),
            Positioned(
              left: _buttonMargin,
              right: _buttonMargin,
              bottom: SolvoSpacing.s12,
              child: ValueListenableBuilder<List<PlottedEquation>>(
                valueListenable: _equations,
                builder: (context, equations, _) => _EquationsButton(
                  count: equations.length,
                  onPressed: _openPanel,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Graph extends StatelessWidget {
  const new({required this.equations, required this.showPoints});

  final List<PlottedEquation> equations;
  final bool showPoints;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return EquationsGraph(
      functions: equations
          .map((equation) => equation.toGraphFunction(colors))
          .toList(),
      points: showPoints
          ? equations
                .expand((equation) => equation.toGraphPoints(colors))
                .toList()
          : const [],
    );
  }
}

/// Opens the [EquationsPanel], and shows how many equations it has.
class _EquationsButton extends StatelessWidget {
  const new({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isEmpty = count == 0;

    // With a large text, it is wider than its space.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SolvoButton(
        label: isEmpty ? 'Add equation' : 'Equations ($count)',
        icon: isEmpty ? Icons.add_rounded : null,
        variant: SolvoButtonVariant.accent,
        onPressed: onPressed,
      ),
    );
  }
}

/// The title and the theme button, floating over the graph.
class _TopBar extends StatelessWidget {
  const new({required this.themeMode});

  final ValueNotifier<ThemeMode> themeMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: SolvoSpacing.s12,
      children: [
        const Flexible(child: _FloatingTitle()),
        _DarkModeToggle(themeMode: themeMode),
      ],
    );
  }
}

class _FloatingTitle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: SolvoBorderRadius.r12,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SolvoSpacing.s16,
            vertical: SolvoSpacing.s8,
          ),
          child: Semantics(
            header: true,
            child: Text(
              'solvo_equations_painter',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge,
            ),
          ),
        ),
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
    return IconButton.filledTonal(
      onPressed: _toggleThemeMode,
      tooltip: 'Switch theme',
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
    );
  }
}
