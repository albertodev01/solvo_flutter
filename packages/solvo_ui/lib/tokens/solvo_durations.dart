import 'package:flutter/animation.dart';

/// The default animation durations.
///
/// Pair each duration with a curve from [SolvoCurves].
abstract final class SolvoDurations {
  /// 150 milliseconds, for press feedback and small state changes.
  static const fast = Duration(milliseconds: 150);

  /// 300 milliseconds, for toggles, fades and element movement.
  static const medium = Duration(milliseconds: 300);

  /// 500 milliseconds, for screen-level transitions and celebrations.
  static const slow = Duration(milliseconds: 500);
}

/// The default animation curves.
abstract final class SolvoCurves {
  /// A symmetric ease, for elements that move from one place to another.
  static const standard = Cubic(0.65, 0, 0.35, 1);

  /// A fast start with a gentle stop, for elements entering the screen.
  static const emphasized = Cubic(0.33, 1, 0.68, 1);

  /// A slight overshoot before settling, for playful feedback such as a
  /// toggle thumb or a score pop.
  static const bounce = Cubic(0.34, 1.56, 0.64, 1);
}
