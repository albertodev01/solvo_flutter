import 'package:flutter/foundation.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

/// {@template equations_graph_controller}
/// Controls which part of the plane an `EquationsGraph` shows.
///
/// Pass one to the graph to move the view from code, for example to focus on
/// a solution, or to listen to the user's panning and zooming:
///
/// ```dart
/// final controller = EquationsGraphController();
/// EquationsGraph(controller: controller, functions: functions);
///
/// controller.value = const GraphViewport(center: Offset(3, 4), range: 2);
/// ```
///
/// The graph repaints when the value changes without rebuilding any widget.
/// Call [dispose] when the controller is no longer needed.
/// {@endtemplate}
class EquationsGraphController extends ValueNotifier<GraphViewport> {
  /// {@macro equations_graph_controller}
  new({
    this.initialViewport = const GraphViewport(),
  }) : super(initialViewport);

  /// How much each [zoomIn] or [zoomOut] call zooms.
  static const zoomStep = 1.2;

  /// The view that [reset] returns to.
  GraphViewport initialViewport;

  /// Zooms in by [zoomStep] around the middle of the graph.
  void zoomIn() => value = value.zoomBy(zoomStep);

  /// Zooms out by [zoomStep] around the middle of the graph.
  void zoomOut() => value = value.zoomBy(1 / zoomStep);

  /// Returns to [initialViewport].
  void reset() => value = initialViewport;
}
