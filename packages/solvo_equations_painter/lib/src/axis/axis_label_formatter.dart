import 'dart:math' as math;

/// Formats a tick [value] for an axis whose ticks are [step] apart.
///
/// Every label on an axis gets the same number of decimals, just enough to
/// tell neighbouring ticks apart: a step of 0.5 gives `0.5, 1.0, 1.5`, a step
/// of 5 gives `5, 10, 15`. This also hides floating-point noise, so
/// `3 * 0.1` prints as `0.3`, and never prints `-0`.
String formatAxisLabel(double value, double step) {
  if (!value.isFinite) {
    return '';
  }

  final decimals = _decimalsFor(step);
  final label = value.toStringAsFixed(decimals);
  final isNegativeZero = label.startsWith('-') && double.parse(label) == 0;

  return isNegativeZero ? label.substring(1) : label;
}

int _decimalsFor(double step) {
  if (!step.isFinite || step <= 0 || step >= 1) {
    return 0;
  }

  // Rounded first so that a step like 0.1, stored as 0.1000000000000000055,
  // does not ask for an extra decimal.
  final exponent = (math.log(step) / math.ln10 * 1e9).round() / 1e9;
  return math.min(-exponent.floor(), 20);
}
