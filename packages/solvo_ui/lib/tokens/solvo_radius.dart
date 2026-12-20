import 'package:flutter/painting.dart';

/// The corner radius scale, in logical pixels.
///
/// Use [SolvoBorderRadius] when a [BorderRadius] is needed, so the common
/// case stays `const`.
abstract final class SolvoRadius {
  /// A 4 logical pixel radius, for small elements such as badges.
  static const double r4 = 4;

  /// An 8 logical pixel radius, for compact controls.
  static const double r8 = 8;

  /// A 12 logical pixel radius, the default for buttons and inputs.
  static const double r12 = 12;

  /// A 16 logical pixel radius, for cards and banners.
  static const double r16 = 16;

  /// A 24 logical pixel radius, for dialogs and large panels.
  static const double r24 = 24;

  /// A radius large enough to turn any control into a pill or a circle.
  static const double rFull = 9999;
}

/// Ready-made [BorderRadius] values for each step of [SolvoRadius].
abstract final class SolvoBorderRadius {
  /// All corners rounded by [SolvoRadius.r4].
  static const r4 = BorderRadius.all(
    Radius.circular(SolvoRadius.r4),
  );

  /// All corners rounded by [SolvoRadius.r8].
  static const r8 = BorderRadius.all(
    Radius.circular(SolvoRadius.r8),
  );

  /// All corners rounded by [SolvoRadius.r12].
  static const r12 = BorderRadius.all(
    Radius.circular(SolvoRadius.r12),
  );

  /// All corners rounded by [SolvoRadius.r16].
  static const r16 = BorderRadius.all(
    Radius.circular(SolvoRadius.r16),
  );

  /// All corners rounded by [SolvoRadius.r24].
  static const r24 = BorderRadius.all(
    Radius.circular(SolvoRadius.r24),
  );

  /// All corners rounded by [SolvoRadius.rFull].
  static const rFull = BorderRadius.all(
    Radius.circular(SolvoRadius.rFull),
  );
}
