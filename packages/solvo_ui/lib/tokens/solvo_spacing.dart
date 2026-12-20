/// The spacing scale, in logical pixels.
///
/// Each name is its value (`s16` is 16), so layouts read the same in code and
/// in design specs. Use these for padding, gaps and margins instead of
/// literals so that spacing stays on the 4-point grid.
abstract final class SolvoSpacing {
  /// 2 logical pixels.
  static const double s2 = 2;

  /// 4 logical pixels.
  static const double s4 = 4;

  /// 8 logical pixels.
  static const double s8 = 8;

  /// 12 logical pixels.
  static const double s12 = 12;

  /// 16 logical pixels.
  static const double s16 = 16;

  /// 20 logical pixels.
  static const double s20 = 20;

  /// 24 logical pixels.
  static const double s24 = 24;

  /// 32 logical pixels.
  static const double s32 = 32;

  /// 40 logical pixels.
  static const double s40 = 40;

  /// 48 logical pixels.
  static const double s48 = 48;

  /// 64 logical pixels.
  static const double s64 = 64;
}
