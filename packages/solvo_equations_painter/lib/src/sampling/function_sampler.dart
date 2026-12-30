import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

/// Called with an error thrown while evaluating a function.
typedef SamplerErrorCallback = void Function(
  Object error,
  StackTrace stackTrace,
);

/// {@template function_sampler}
/// Turns a [FunctionEvaluator] into polylines in screen coordinates.
///
/// The function is evaluated [samplesPerPixel] times per logical pixel of
/// width. Consecutive samples are joined into one polyline unless:
///
/// - either sample is undefined (NaN, infinite, or the evaluator threw), or
/// - the jump between them is a discontinuity, such as the asymptote of
///   `tan(x)` or the step of `floor(x)`.
///
/// Telling a discontinuity apart from a steep but continuous curve (like
/// `y = 1000x`) needs more samples. A pair of samples is checked only when it
/// is suspicious: it jumps by more than [suspiciousJump] pixels and either
/// changes direction or jumps far more than the previous pair. The interval
/// is then bisected up to [maxBisections] times.
/// {@endtemplate}
class FunctionSampler extends Equatable {
  /// {@macro function_sampler}
  const new({
    this.samplesPerPixel = 1,
    this.maxBisections = 12,
    this.suspiciousJump = 4,
  }) : assert(samplesPerPixel > 0, 'samplesPerPixel must be positive'),
       assert(maxBisections >= 0, 'maxBisections must not be negative'),
       assert(suspiciousJump > 0, 'suspiciousJump must be positive');

  /// How many times the function is evaluated per logical pixel of width.
  final double samplesPerPixel;

  /// The most bisections spent deciding whether a jump is a discontinuity.
  final int maxBisections;

  /// The jump, in logical pixels, below which two samples are always joined.
  final double suspiciousJump;

  /// Samples [evaluator] over the width of a graph of [size] showing
  /// [viewport].
  ///
  /// Returns the polylines to draw, each with at least two points. The first
  /// error thrown by [evaluator] in this call is passed to [onError]; the
  /// failing sample becomes a gap either way.
  List<List<Offset>> sample({
    required FunctionEvaluator evaluator,
    required GraphViewport viewport,
    required Size size,
    SamplerErrorCallback? onError,
  }) {
    if (size.isEmpty) {
      return const [];
    }

    return _SamplingRun(
      sampler: this,
      evaluator: evaluator,
      viewport: viewport,
      size: size,
      onError: onError,
    ).run();
  }

  /// Samples the area between [evaluator] and the x axis, from the logical x
  /// coordinate [start] to [end], on a graph of [size] showing [viewport].
  ///
  /// Returns the polygons to fill. There is more than one when the function is
  /// undefined somewhere in the interval, and none when the interval is not
  /// visible. The area is filled up to the edges of the graph even where the
  /// curve itself is too far away to be drawn.
  ///
  /// Errors are handled as in [sample].
  List<List<Offset>> sampleArea({
    required FunctionEvaluator evaluator,
    required GraphViewport viewport,
    required Size size,
    required double start,
    required double end,
    SamplerErrorCallback? onError,
  }) {
    if (size.isEmpty) {
      return const [];
    }

    return _SamplingRun(
      sampler: this,
      evaluator: evaluator,
      viewport: viewport,
      size: size,
      onError: onError,
    ).runArea(start, end);
  }

  @override
  List<Object?> get props => [samplesPerPixel, maxBisections, suspiciousJump];
}

/// The state of one [FunctionSampler.sample] or [FunctionSampler.sampleArea]
/// call.
class _SamplingRun {
  new({
    required this.sampler,
    required this.evaluator,
    required this.viewport,
    required this.size,
    required this.onError,
  }) : _pixelsPerUnitX = viewport.pixelsPerUnit(size),
       _pixelsPerUnitY = viewport.pixelsPerUnitY(size),
       _halfWidth = size.width / 2,
       _halfHeight = size.height / 2,
       _minY = -size.height,
       _maxY = size.height * 2;

  final FunctionSampler sampler;
  final FunctionEvaluator evaluator;
  final GraphViewport viewport;
  final Size size;
  final SamplerErrorCallback? onError;

  final double _pixelsPerUnitX;
  final double _pixelsPerUnitY;
  final double _halfWidth;
  final double _halfHeight;
  final double _minY;
  final double _maxY;

  final _polylines = <List<Offset>>[];
  List<Offset>? _current;
  var _hasReportedError = false;

  List<List<Offset>> run() {
    final count = (size.width * sampler.samplesPerPixel).ceil();
    Offset? previous;
    var previousJump = 0.0;

    for (var i = 0; i <= count; i++) {
      final x = i == count ? size.width : i / sampler.samplesPerPixel;
      final y = _screenY(x);

      if (y == null) {
        _close();
        previous = null;
        previousJump = 0;
        continue;
      }

      final point = Offset(x, y);
      if (previous != null) {
        final jump = point.dy - previous.dy;
        _join(previous, point, previousJump);
        previousJump = jump;
      }
      previous = point;
    }

    _close();
    return _polylines;
  }

  List<List<Offset>> runArea(double start, double end) {
    final left = math.max<double>(0, _screenX(start));
    final right = math.min(size.width, _screenX(end));
    if (left >= right) {
      return const [];
    }

    final axisY = _clampY(_halfHeight + viewport.center.dy * _pixelsPerUnitY);
    final count = ((right - left) * sampler.samplesPerPixel).ceil();

    for (var i = 0; i <= count; i++) {
      final x = i == count ? right : left + i / sampler.samplesPerPixel;
      final y = _screenY(x);

      if (y == null) {
        _closeArea(axisY);
      } else {
        (_current ??= [Offset(x, axisY)]).add(Offset(x, _clampY(y)));
      }
    }

    _closeArea(axisY);
    return _polylines;
  }

  double _screenX(double logicalX) {
    return _halfWidth + (logicalX - viewport.center.dx) * _pixelsPerUnitX;
  }

  /// Moves [y] inside the vertical band, whose edges are not visible.
  double _clampY(double y) => y.clamp(_minY, _maxY);

  /// Evaluates the function at screen [x] and returns the screen y, or null
  /// where the function is undefined.
  double? _screenY(double x) {
    final logicalX = viewport.center.dx + (x - _halfWidth) / _pixelsPerUnitX;

    final double logicalY;
    try {
      logicalY = evaluator(logicalX);
    } on Object catch (error, stackTrace) {
      _report(error, stackTrace);
      return null;
    }

    final y = _halfHeight - (logicalY - viewport.center.dy) * _pixelsPerUnitY;
    return y.isFinite ? y : null;
  }

  void _report(Object error, StackTrace stackTrace) {
    if (!_hasReportedError) {
      _hasReportedError = true;
      onError?.call(error, stackTrace);
    }
  }

  void _join(Offset from, Offset to, double previousJump) {
    final bothAbove = from.dy < _minY && to.dy < _minY;
    final bothBelow = from.dy > _maxY && to.dy > _maxY;
    if (bothAbove || bothBelow) {
      _close();
      return;
    }

    if (_isSuspicious(to.dy - from.dy, previousJump) &&
        !_isContinuous(from, to)) {
      _close();
      return;
    }

    _addClipped(from, to);
  }

  bool _isSuspicious(double jump, double previousJump) {
    if (jump.abs() <= sampler.suspiciousJump) {
      return false;
    }

    final changesDirection = jump.sign != previousJump.sign;
    final grows = jump.abs() > 2 * previousJump.abs();
    return changesDirection || grows;
  }

  /// Bisects towards the larger half of the jump between [from] and [to].
  bool _isContinuous(Offset from, Offset to) {
    final initialJump = (to.dy - from.dy).abs();
    var left = from;
    var right = to;
    var jump = initialJump;

    for (var i = 0; i < sampler.maxBisections; i++) {
      final middleX = (left.dx + right.dx) / 2;
      final middleY = _screenY(middleX);
      if (middleY == null) {
        return false;
      }

      final middle = Offset(middleX, middleY);
      final leftJump = (middle.dy - left.dy).abs();
      final rightJump = (right.dy - middle.dy).abs();
      if (leftJump >= rightJump) {
        right = middle;
        jump = leftJump;
      } else {
        left = middle;
        jump = rightJump;
      }

      if (jump <= sampler.suspiciousJump) {
        return true;
      }
    }

    // A continuous curve's jump halves with each bisection; allow a factor
    // of eight for curvature before calling it a discontinuity.
    final expected = initialJump / (1 << sampler.maxBisections);
    return jump <= expected * 8;
  }

  /// Adds the part of the segment from [from] to [to] that lies inside the
  /// vertical band, interpolating where it crosses the band's edges.
  void _addClipped(Offset from, Offset to) {
    var enter = 0.0;
    var exit = 1.0;
    final deltaY = to.dy - from.dy;

    if (deltaY != 0) {
      final atMin = (_minY - from.dy) / deltaY;
      final atMax = (_maxY - from.dy) / deltaY;
      enter = atMin < atMax ? atMin : atMax;
      exit = atMin < atMax ? atMax : atMin;
      enter = enter < 0 ? 0 : enter;
      exit = exit > 1 ? 1 : exit;
    }

    final start = enter == 0 ? from : from + (to - from) * enter;
    final end = exit == 1 ? to : from + (to - from) * exit;

    if (enter > 0) {
      _close();
    }
    (_current ??= [start]).add(end);

    if (exit < 1) {
      _close();
    }
  }

  /// Ends the current polygon on the x axis, where it also starts.
  void _closeArea(double axisY) {
    _current?.add(Offset(_current!.last.dx, axisY));
    _close();
  }

  void _close() {
    final current = _current;
    if (current != null && current.length > 1) {
      _polylines.add(current);
    }
    _current = null;
  }
}
