import 'package:material_ui/material_ui.dart';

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
    super.key,
  });

  /// Called when the zoom in button is pressed.
  final VoidCallback? onZoomIn;

  /// Called when the zoom out button is pressed.
  final VoidCallback? onZoomOut;

  /// Called when the reset button is pressed.
  final VoidCallback? onReset;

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
              tooltip: 'Reset view',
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
                  tooltip: 'Zoom in',
                  onPressed: onZoomIn,
                ),
              if (onZoomOut != null)
                _ControlButton(
                  icon: Icons.remove,
                  tooltip: 'Zoom out',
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
