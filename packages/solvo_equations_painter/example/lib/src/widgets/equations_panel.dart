import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter_example/src/models/models.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template equations_panel}
/// The content of the bottom sheet that lists the plotted equations, lets the
/// user add or remove them, and shows or hides their notable points.
///
/// The panel keeps no state: the parent owns [equations] and [showPoints] and
/// updates them with [onAdd], [onRemove] and [onShowPointsChanged].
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
    required this.onDone,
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

  /// Called when the user wants to go back to the graph.
  final VoidCallback onDone;

  /// The part of the window that the panel can cover.
  static const maxHeightFraction = 0.55;

  /// The height the panel can always have, if the window is tall enough.
  static const _minMaxHeight = 240.0;

  /// Shows the panel returned by [builder] in a bottom sheet.
  ///
  /// The graph behind it stays bright, because the curves change while the
  /// panel is open. The sheet can't be dragged, because the same gesture
  /// scrolls the equations.
  static Future<void> show(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    final colors = context.colors;

    return showModalBottomSheet<void>(
      context: context,
      builder: builder,
      isScrollControlled: true,
      enableDrag: false,
      barrierColor: Colors.transparent,
      barrierLabel: 'Done',
      backgroundColor: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.border),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SolvoRadius.r24),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.max(height * maxHeightFraction, _minMaxHeight),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SolvoSpacing.s16,
                SolvoSpacing.s16,
                SolvoSpacing.s16,
                SolvoSpacing.s12,
              ),
              child: _Header(
                available: available,
                onAdd: onAdd,
                onDone: onDone,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  SolvoSpacing.s16,
                  0,
                  SolvoSpacing.s16,
                  SolvoSpacing.s16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: SolvoSpacing.s16,
                  children: [
                    _EquationsList(equations: equations, onRemove: onRemove),
                    _ShowPointsToggle(
                      value: showPoints,
                      onChanged: onShowPointsChanged,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The buttons go below the title when there is no room for them.
class _Header extends StatelessWidget {
  const new({
    required this.available,
    required this.onAdd,
    required this.onDone,
  });

  final List<EquationPreset> available;
  final ValueChanged<EquationPreset> onAdd;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SolvoSpacing.s8,
      runSpacing: SolvoSpacing.s8,
      children: [
        Semantics(
          header: true,
          child: Text('Equations', style: context.textTheme.titleLarge),
        ),
        Wrap(
          spacing: SolvoSpacing.s8,
          runSpacing: SolvoSpacing.s8,
          children: [
            _AddEquationButton(available: available, onAdd: onAdd),
            SolvoButton(
              label: 'Done',
              variant: SolvoButtonVariant.accent,
              onPressed: onDone,
            ),
          ],
        ),
      ],
    );
  }
}

/// The plotted equations, with a short message when there are none or no more
/// can be added.
class _EquationsList extends StatelessWidget {
  const new({required this.equations, required this.onRemove});

  final List<PlottedEquation> equations;
  final ValueChanged<PlottedEquation> onRemove;

  @override
  Widget build(BuildContext context) {
    final message = switch (equations.length) {
      0 => 'No equations selected.',
      >= PlottedEquation.maxCount =>
        'You can plot up to ${PlottedEquation.maxCount} equations.',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SolvoSpacing.s8,
      children: [
        ...equations.map(
          (equation) => _EquationTile(
            equation: equation,
            onRemove: () => onRemove(equation),
          ),
        ),
        if (message != null)
          Text(
            message,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
      ],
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
            _ColorSwatch(color: equation.colorOf(context.colors)),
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
          label: 'Add',
          icon: Icons.add_rounded,
          variant: SolvoButtonVariant.outline,
          onPressed: available.isEmpty ? null : () => _toggle(controller),
        );
      },
    );
  }
}
