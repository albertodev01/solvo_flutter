/// {@template root_method}
/// The ways to find a root of a function, in the order they are shown.
///
/// The names are in the saved calculations: changing them loses the choice.
/// {@endtemplate}
enum RootMethod {
  /// Follows the tangent of the curve.
  newton(startNames: ['x₀'], followsLines: true),

  /// Follows the line through the last two guesses.
  secant(startNames: ['x₀', 'x₁'], followsLines: true),

  /// Like [newton], but it doesn't need the derivative.
  steffensen(startNames: ['x₀'], followsLines: true),

  /// Halves the interval at every step.
  bisection(startNames: ['a', 'b'], needsInterval: true),

  /// Combines bisection with faster methods.
  brent(startNames: ['a', 'b'], needsInterval: true),

  /// Follows the line through the ends of an interval that shrinks.
  regulaFalsi(
    startNames: ['a', 'b'],
    needsInterval: true,
    followsLines: true,
  ),

  /// Follows the line through a guess and one of the ends of the interval,
  /// which don't change.
  chords(startNames: ['a', 'b'], needsInterval: true, followsLines: true),

  /// Like [regulaFalsi], but it follows an exponential curve.
  ridders(startNames: ['a', 'b'], needsInterval: true);

  /// {@macro root_method}
  new({
    required this.startNames,
    this.needsInterval = false,
    this.followsLines = false,
  });

  /// The mathematical names of the starting points, which are one or two.
  final List<String> startNames;

  /// Whether the starting points are the ends of an interval that contains the
  /// root, where the function must have opposite signs.
  final bool needsInterval;

  /// Whether each guess is where a straight line from the previous one meets
  /// the x axis.
  final bool followsLines;

  /// Whether there are two starting points.
  bool get hasTwoStarts => startNames.length == 2;
}
