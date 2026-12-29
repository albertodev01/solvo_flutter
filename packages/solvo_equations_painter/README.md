# solvo_equations_painter

An interactive Cartesian plane that plots functions. User pan by dragging and zoom by pinching, with the mouse wheel, or with the buttons along the bottom. Zooming keeps the point under the fingers or the mouse where it is.

```dart
double parabola(double x) => 2 * x * x - 6 * x + 1;
double line(double x) => x - 2;

EquationsGraph(
  functions: const [
    GraphFunction(evaluator: parabola, color: Colors.blue),
    GraphFunction(evaluator: line, color: Colors.orange, strokeWidth: 3),
  ],
)
```

## Points

Mark points on the plane, such as roots or initial guesses, with `points`. A point is either a solid circle (`GraphPointStyle.filled`, the default) or a ring around a hollow middle (`GraphPointStyle.outlined`), and can carry a `label` drawn in a rounded box above it:

```dart
EquationsGraph(
  functions: functions,
  points: const [
    GraphPoint(x: 2, y: 3, color: Colors.orange, label: 'x₀ = 2'),
    GraphPoint(
      x: 0.739085,
      y: 0,
      color: Colors.orange,
      style: GraphPointStyle.outlined,
      label: 'root ≈ 0.739085',
    ),
  ],
)
```

Points are painted above every curve, and labels above every point. A label moves below its point when there is no room above it, and stays inside the left and right edges of the graph. Points with a non-finite coordinate are not drawn. The label colors, the label text style and the fill inside outlined points come from `EquationsGraphStyle`.

## Guides

Draw dashed lines between two points with `guides`, for example to link a point of a curve to the x axis:

```dart
EquationsGraph(
  functions: functions,
  guides: const [
    GraphGuide(
      start: Offset(2, 3),
      end: Offset(2, 0),
      color: Colors.grey,
    ),
  ],
)
```

Guides are painted below every curve. With `isDashed: false` they are solid, for example to draw a vertical line, which isn't a function of x. Dashes have the same length at every zoom level. Guides with a non-finite coordinate are not drawn.

## Areas

Set `showArea` to color the area between a curve and the x axis, for example to show a definite integral. `areaStart` and `areaEnd` limit it to an interval; without them, it covers the whole graph:

```dart
EquationsGraph(
  functions: const [
    GraphFunction(
      evaluator: math.sin,
      color: Colors.orange,
      showArea: true,
      areaStart: 0,
      areaEnd: math.pi,
    ),
  ],
)
```

The area has a lighter version of the curve's color and is painted below every curve. It has a gap where the function is undefined.

## Undefined points and discontinuities

Return `double.nan` (or throw) where a function is undefined, and the graph leaves a gap there. Asymptotes such as those of `tan(x)` or `1 / x`, and jumps such as those of `floor(x)`, are detected and not joined by a line, while steep continuous curves such as `y = 1000x` are drawn in full.

Errors thrown by an evaluator are reported once per function, through `onEvaluationError` or, when it is null, `FlutterError.reportError`.

## Controlling the view

By default both axes share one scale. `range` is the distance from the middle of the graph to its nearest edge, so a 400×800 graph with a range of 10 shows x from -10 to 10 and y from -20 to 20. Pass an `EquationsGraphController` to move the view from code or to listen to the player's panning and zooming.

For example:

```dart
// In the state class
final controller = EquationsGraphController();

// Inside your widget tree
EquationsGraph(controller: controller, functions: functions);

controller.value = const GraphViewport(center: Offset(3, 4), range: 2);
controller.zoomIn();
controller.reset();
```

A function that is much taller than it is wide is easier to read with a different scale on each axis. `GraphViewport.fit` shows a whole rectangle of the plane, given in logical units with the smallest y value as its `top`:

```dart
controller.value = GraphViewport.fit(
  const Rect.fromLTRB(-3.5, -8, 4.5, 12),
  graphSize,
);
```

The names of the buttons are in English. Pass `EquationsGraphTooltips` as `tooltips` to translate them.

The graph repaints when the controller changes without rebuilding any widget.

## Layout and style

The graph fills the space it is given. Where that space is unbounded, as in a `Column` or a `ListView`, it is at most `EquationsGraph.fallbackSize` (300) in that direction. By default the axes, grid and labels follow the ambient `Theme`. Pass a `style` to change them:

```dart
EquationsGraph(
  style: EquationsGraphStyle.fromTheme(Theme.of(context)).copyWith(
    gridColor: Colors.transparent,
  ),
)
```

Labels scale with the user's text size setting. `showZoomControls` and `showResetButton` hide the buttons.
