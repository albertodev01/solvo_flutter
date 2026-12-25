import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/plot/model/expression_evaluator.dart';

/// {@template plot_function}
/// One of the functions of the plot, as typed by the user.
/// {@endtemplate}
class PlotFunction extends Equatable {
  /// Creates a function by reading [text], which may not be valid.
  new({
    required this.id,
    required this.text,
    required this.colorIndex,
    this.isVisible = true,
  }) : evaluator = ExpressionEvaluator.tryParse(text);

  const new _({
    required this.id,
    required this.text,
    required this.colorIndex,
    required this.isVisible,
    required this.evaluator,
  });

  /// How many colors there are before they repeat.
  static const colorCount = 6;

  /// Tells this function apart from the others, even when the text is equal.
  final int id;

  /// What the user typed.
  final String text;

  /// The position of the color of the curve, below [colorCount].
  final int colorIndex;

  /// Whether the user wants to see the curve.
  final bool isVisible;

  /// Evaluates the function, or null when [text] is not valid.
  final ExpressionEvaluator? evaluator;

  /// Whether [text] can't be read. An empty text is not an error.
  bool get isInvalid => evaluator == null && text.trim().isNotEmpty;

  /// Whether there is a curve to draw.
  bool get isDrawn => isVisible && evaluator != null;

  /// Returns a copy of this function that reads [text] instead.
  PlotFunction withText(String text) {
    return PlotFunction(
      id: id,
      text: text,
      colorIndex: colorIndex,
      isVisible: isVisible,
    );
  }

  /// Returns a copy of this function that is shown or hidden.
  PlotFunction withVisibility({required bool isVisible}) {
    return PlotFunction._(
      id: id,
      text: text,
      colorIndex: colorIndex,
      isVisible: isVisible,
      evaluator: evaluator,
    );
  }

  @override
  List<Object?> get props => [id, text, colorIndex, isVisible];
}
