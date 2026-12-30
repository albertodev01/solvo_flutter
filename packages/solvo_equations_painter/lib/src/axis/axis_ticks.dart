import 'dart:math' as math;

/// The most ticks [tickValues] returns, so that a degenerate step can never
/// stall a frame.
const maxTickCount = 1000;

/// Rounds [rawStep] up to a "nice" step: 1, 2 or 5 times a power of ten.
///
/// Grid lines spaced by a nice step land on round numbers that are easy to
/// read, such as 0.2, 0.4, 0.6 or 50, 100, 150. Returns `1` when [rawStep] is
/// not a positive finite number.
double niceStep(double rawStep) {
  if (!rawStep.isFinite || rawStep <= 0) {
    return 1;
  }

  final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor());
  final normalized = rawStep / magnitude;

  final double nice;
  if (normalized <= 1) {
    nice = 1;
  } else if (normalized <= 2) {
    nice = 2;
  } else if (normalized <= 5) {
    nice = 5;
  } else {
    nice = 10;
  }

  return nice * magnitude;
}

/// The multiples of [step] between [min] and [max], both included.
///
/// Returns at most [maxTickCount] values, and none when the arguments are
/// not finite or [step] is not positive. A tick at zero is always `0.0`,
/// never `-0.0`.
List<double> tickValues({
  required double min,
  required double max,
  required double step,
}) {
  if (!min.isFinite || !max.isFinite || !step.isFinite || step <= 0) {
    return const [];
  }

  final first = (min / step).ceil();
  final last = (max / step).floor();
  final count = math.min(last - first + 1, maxTickCount);

  return [
    for (var i = 0; i < count; i++)
      if (first + i == 0) 0.0 else (first + i) * step,
  ];
}
