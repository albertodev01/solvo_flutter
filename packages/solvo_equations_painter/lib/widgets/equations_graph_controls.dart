import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// {@template equations_graph_tooltips}
/// The names of the buttons of an `EquationsGraph`, shown on hover and read by
/// screen readers.
///
/// They are in English by default; pass translated ones where needed.
/// {@endtemplate}
class EquationsGraphTooltips extends Equatable {
  /// {@macro equations_graph_tooltips}
  const new({
    this.reset = 'Reset view',
    this.zoomIn = 'Zoom in',
    this.zoomOut = 'Zoom out',
  });

  /// The name of the button that resets panning and zooming.
  final String reset;

  /// The name of the zoom in button.
  final String zoomIn;

  /// The name of the zoom out button.
  final String zoomOut;

  @override
  List<Object?> get props => [reset, zoomIn, zoomOut];
}

/// {@template equations_graph_controls}
/// The zoom and reset buttons shown along the bottom of an `EquationsGraph`.
///
/// The reset button sits on the left and the zoom buttons on the right. A
/// button is hidden when its callback is null. The space between buttons
/// lets gestures through to the graph below.
/// {@endtemplate}
class EquationsGraphControls extends StatelessWidget {
  /// {@macro equations_graph_controls}
  const new({
    this.onZoomIn,
    this.onZoomOut,
    this.onReset,
    this.tooltips = const EquationsGraphTooltips(),
    super.key,
  });

  /// Called when the zoom in button is pressed.
  final VoidCallback? onZoomIn;

  /// Called when the zoom out button is pressed.
  final VoidCallback? onZoomOut;

  /// Called when the reset button is pressed.
  final VoidCallback? onReset;

  /// {@macro equations_graph_tooltips}
  final EquationsGraphTooltips tooltips;

  /// The space between the buttons and the edges of the graph.
  static const padding = 12.0;

  /// The space between the zoom buttons.
  static const spacing = 8.0;

  @override
  Widget build(BuildContext context) {
    final onZoomIn = this.onZoomIn;
    final onZoomOut = this.onZoomOut;
    final onReset = this.onReset;

    return Padding(
      padding: const EdgeInsets.all(padding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (onReset != null)
            _ControlButton(
              icon: Icons.center_focus_strong,
              tooltip: tooltips.reset,
              onPressed: onReset,
            ),
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing,
            children: [
              if (onZoomIn != null)
                _ControlButton(
                  icon: Icons.add,
                  tooltip: tooltips.zoomIn,
                  onPressed: onZoomIn,
                ),
              if (onZoomOut != null)
                _ControlButton(
                  icon: Icons.remove,
                  tooltip: tooltips.zoomOut,
                  onPressed: onZoomOut,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}
