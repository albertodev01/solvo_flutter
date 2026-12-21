import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template equations_panel}
/// The side panel that lists the plotted equations, lets the user add or
/// remove them, and shows or hides their notable points. The panel keeps no
/// state: the parent owns [equations] and [showPoints] and updates them with
/// [onAdd], [onRemove] and [onShowPointsChanged].
/// {@endtemplate}
class EquationsPanel extends StatelessWidget {
  /// {@macro equations_panel}
  const new({
    required this.equations,
    required this.available,
    required this.onAdd,
    required this.onRemove,
    required this.showPoints,
    required this.onShowPointsChanged,
    super.key,
  });

  /// The equations on the graph, in the order they were added.
  final List<PlottedEquation> equations;

  /// The presets that can still be added; when empty, adding is disabled.
  final List<EquationPreset> available;

  /// Called with the preset the user picked from the add menu.
  final ValueChanged<EquationPreset> onAdd;

  /// Called with the equation whose remove button the user tapped.
  final ValueChanged<PlottedEquation> onRemove;

  /// Whether the graph marks the notable points of each equation.
  final bool showPoints;

  /// Called with the new value when the user flips the points toggle.
  final ValueChanged<bool> onShowPointsChanged;

  @override
  Widget build(BuildContext context) {
    final panelContent = equations.isEmpty
        ? const _EmptyEquations()
        : _EquationsList(
            equations: equations,
            onRemove: onRemove,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: SolvoBorderRadius.r16,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SolvoSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SolvoSpacing.s16,
          children: [
            Text(
              'Equations',
              style: context.textTheme.titleLarge,
            ),
            Expanded(
              child: panelContent,
            ),
            _ShowPointsToggle(
              value: showPoints,
              onChanged: onShowPointsChanged,
            ),
            _AddEquationButton(
              available: available,
              onAdd: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyEquations extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No equations selected.',
        textAlign: TextAlign.center,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}

class _EquationsList extends StatelessWidget {
  const new({required this.equations, required this.onRemove});

  final List<PlottedEquation> equations;
  final ValueChanged<PlottedEquation> onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: equations.length,
      separatorBuilder: (_, _) => const SizedBox(
        height: SolvoSpacing.s8,
      ),
      itemBuilder: (context, index) {
        final equation = equations[index];
        return _EquationTile(
          equation: equation,
          onRemove: () => onRemove(equation),
        );
      },
    );
  }
}

class _EquationTile extends StatelessWidget {
  const new({required this.equation, required this.onRemove});

  final PlottedEquation equation;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final label = equation.preset.label;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: SolvoBorderRadius.r12,
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: SolvoSpacing.s12,
          right: SolvoSpacing.s4,
          top: SolvoSpacing.s4,
          bottom: SolvoSpacing.s4,
        ),
        child: Row(
          spacing: SolvoSpacing.s12,
          children: [
            _ColorSwatch(color: equation.color),
            Expanded(
              child: Text(
                'y = $label',
                style: context.textTheme.titleMedium,
              ),
            ),
            IconButton(
              onPressed: onRemove,
              tooltip: 'Remove $label',
              color: context.colors.textSecondary,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const new({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: SolvoSpacing.s12,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _ShowPointsToggle extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: SolvoSpacing.s12,
      children: [
        Expanded(
          child: Text(
            'Show points',
            style: context.textTheme.titleMedium,
          ),
        ),
        SolvoToggle(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _AddEquationButton extends StatelessWidget {
  const new({required this.available, required this.onAdd});

  final List<EquationPreset> available;
  final ValueChanged<EquationPreset> onAdd;

  void _toggle(MenuController controller) {
    if (controller.isOpen) {
      controller.close();
    } else {
      controller.open();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.background),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: SolvoBorderRadius.r12),
        ),
      ),
      menuChildren: available
          .map(
            (preset) => MenuItemButton(
              onPressed: () => onAdd(preset),
              child: Text('y = ${preset.label}'),
            ),
          )
          .toList(),
      builder: (context, controller, _) {
        return SolvoButton(
          label: 'Add equation',
          icon: Icons.add_rounded,
          variant: SolvoButtonVariant.accent,
          onPressed: available.isEmpty ? null : () => _toggle(controller),
        );
      },
    );
  }
}
