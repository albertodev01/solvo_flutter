import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// {@template equations_graph_style}
/// The colors, strokes and text style of the axes, grid and labels of an
/// `EquationsGraph`.
///
/// Use [EquationsGraphStyle.fromTheme] to follow the app's color scheme,
/// which is also what the graph does when no style is given:
///
/// ```dart
/// EquationsGraph(
///   style: EquationsGraphStyle.fromTheme(Theme.of(context)).copyWith(
///     gridColor: Colors.transparent,
///   ),
/// )
/// ```
/// {@endtemplate}
class EquationsGraphStyle extends Equatable {
  /// {@macro equations_graph_style}
  const new({
    required this.axisColor,
    required this.gridColor,
    required this.labelStyle,
    required this.labelBackgroundColor,
    this.axisStrokeWidth = 2,
    this.gridStrokeWidth = 1,
    this.minGridSpacing = 72,
  }) : assert(minGridSpacing > 0, 'minGridSpacing must be positive');

  /// A style built from the color scheme and text theme of [theme].
  factory fromTheme(ThemeData theme) {
    final colors = theme.colorScheme;
    final baseLabelStyle = theme.textTheme.labelSmall ?? const TextStyle();

    return EquationsGraphStyle(
      axisColor: colors.onSurface,
      gridColor: colors.outlineVariant,
      labelStyle: baseLabelStyle.copyWith(
        color: colors.onSurfaceVariant,
        fontSize: 10,
      ),
      labelBackgroundColor: colors.surface,
    );
  }

  /// The color of the x and y axes.
  final Color axisColor;

  /// The color of the grid lines.
  final Color gridColor;

  /// The text style of the numbers along the axes.
  ///
  /// The graph scales it with the user's text scale setting.
  final TextStyle labelStyle;

  /// The color behind each label, so grid lines don't cross the numbers.
  final Color labelBackgroundColor;

  /// The width of the x and y axes, in logical pixels.
  final double axisStrokeWidth;

  /// The width of the grid lines, in logical pixels.
  final double gridStrokeWidth;

  /// The smallest gap between grid lines, in logical pixels.
  ///
  /// The grid step is the smallest round number (1, 2 or 5 times a power of
  /// ten) that keeps lines at least this far apart.
  final double minGridSpacing;

  /// Returns a copy of this style with the given fields replaced.
  EquationsGraphStyle copyWith({
    Color? axisColor,
    Color? gridColor,
    TextStyle? labelStyle,
    Color? labelBackgroundColor,
    double? axisStrokeWidth,
    double? gridStrokeWidth,
    double? minGridSpacing,
  }) {
    return EquationsGraphStyle(
      axisColor: axisColor ?? this.axisColor,
      gridColor: gridColor ?? this.gridColor,
      labelStyle: labelStyle ?? this.labelStyle,
      labelBackgroundColor: labelBackgroundColor ?? this.labelBackgroundColor,
      axisStrokeWidth: axisStrokeWidth ?? this.axisStrokeWidth,
      gridStrokeWidth: gridStrokeWidth ?? this.gridStrokeWidth,
      minGridSpacing: minGridSpacing ?? this.minGridSpacing,
    );
  }

  @override
  List<Object?> get props => [
    axisColor,
    gridColor,
    labelStyle,
    labelBackgroundColor,
    axisStrokeWidth,
    gridStrokeWidth,
    minGridSpacing,
  ];
}
