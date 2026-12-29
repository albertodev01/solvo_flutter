import 'dart:math' as math;

import 'package:equations/equations.dart' show Complex;

/// Extension method on many [Complex] values.
extension ComplexIterableExtension on Iterable<Complex> {
  /// The size of the largest value. There must be at least one.
  double get largestSize => map((value) => value.abs()).reduce(math.max);
}
