import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_app/l10n/l10n.dart';
import 'package:solvo_equations_painter/solvo_equations_painter.dart';
import 'package:solvo_ui/solvo_ui.dart';

/// {@template integral_graph}
/// The function with the area of its integral, and the bounds on the x axis.
///
/// A new integral moves the view to its area. When the size changes, the area
/// is shown again unless the user has moved the view.
/// {@endtemplate}
class IntegralGraph extends StatefulWidget {
  /// {@macro integral_graph}
  const new({
    required this.solution,
    super.key,
  });

  /// The integral to show, or null for an empty plane.
  final IntegralSolution? solution;

  @override
  State<IntegralGraph> createState() => _IntegralGraphState();
}

class _IntegralGraphState extends State<IntegralGraph> {
  final _controller = EquationsGraphController();

  /// The integral that the view was last moved to.
  DefiniteIntegral? _shown;

  void _fit(IntegralSolution solution, Size size) {
    final isNew = solution.integral != _shown;
    final wasMoved = _controller.value != _controller.initialViewport;
    _shown = solution.integral;

    _controller.initialViewport = _viewportFor(solution.bounds, size);
    if (isNew || !wasMoved) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = context.colors.accent;
    final solution = widget.solution;
    final integral = solution?.integral;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(borderRadius: SolvoBorderRadius.r16),
      foregroundDecoration: BoxDecoration(
        borderRadius: SolvoBorderRadius.r16,
        border: Border.all(
          color: context.colors.border,
          width: SolvoSpacing.s2,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (solution != null) {
            _fit(solution, constraints.biggest);
          }

          return EquationsGraph(
            controller: _controller,
            functions: [
              if (integral != null)
                GraphFunction(
                  evaluator: integral.evaluator.evaluate,
                  color: color,
                  strokeWidth: 3,
                  showArea: true,
                  areaStart: math.min(integral.lower, integral.upper),
                  areaEnd: math.max(integral.lower, integral.upper),
                ),
            ],
            points: [
              if (integral != null) ...[
                GraphPoint(
                  x: integral.lower,
                  y: 0,
                  color: color,
                  label: 'a = ${integral.lowerLabel}',
                ),
                GraphPoint(
                  x: integral.upper,
                  y: 0,
                  color: color,
                  label: 'b = ${integral.upperLabel}',
                ),
              ],
            ],
            tooltips: EquationsGraphTooltips(
              reset: l10n.graphResetAction,
              zoomIn: l10n.graphZoomInAction,
              zoomOut: l10n.graphZoomOutAction,
            ),
            semanticsLabel: integral == null
                ? l10n.plotGraphLabel(0)
                : l10n.integralGraphLabel(integral.functionLabel),
          );
        },
      ),
    );
  }
}

/// The space on each side of the area, in logical pixels, where the buttons
/// don't cover the labels of the bounds.
const _sideInset = 80.0;

/// How much taller than the area the view is.
const _heightMargin = 1.4;

/// The smallest part of the width that the area can take.
const _minWidthFraction = 0.25;

/// The view of a graph of [size] that shows [bounds].
///
/// Both axes have the same scale, so a very tall curve would make the interval
/// too narrow to see. In that case only the part near the x axis is visible.
GraphViewport _viewportFor(Rect bounds, Size size) {
  if (size.isEmpty) {
    return const GraphViewport();
  }

  // An interval or a function that is always zero still needs some space.
  final width = math.max(bounds.width, 1);
  final height = math.max(bounds.height, 1) * _heightMargin;
  final usableWidth = math.max(size.width - 2 * _sideInset, size.width / 2);
  final widthScale = usableWidth / width;
  final scale = math.max(
    math.min(widthScale, size.height / height),
    widthScale * _minWidthFraction,
  );

  final range = (size.shortestSide / (2 * scale)).clamp(
    GraphViewport.minRange,
    GraphViewport.maxRange,
  );
  final visibleHeight = size.height * 2 * range / size.shortestSide;
  final isAbove = bounds.bottom >= -bounds.top;
  final centerY = height <= visibleHeight
      ? bounds.center.dy
      : visibleHeight * (isAbove ? 0.3 : -0.3);

  return GraphViewport(
    center: Offset(bounds.center.dx, centerY),
    range: range,
  );
}
