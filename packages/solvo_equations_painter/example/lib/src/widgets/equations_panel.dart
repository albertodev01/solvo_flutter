import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template equations_panel}
/// The side panel that lists the plotted equations and lets the user add or
/// remove them. The panel keeps no state: the parent owns [equations] and
/// updates them with [onAdd] and [onRemove].
/// {@endtemplate}
class EquationsPanel extends StatelessWidget {
  /// {@macro equations_panel}
  const new({
    required this.equations,
    required this.available,
    required this.onAdd,
    required this.onRemove,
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

/// The hint shown in place of the list when nothing is plotted.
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

/// The dot that ties a list entry to its curve on the graph.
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
