// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';
import 'package:solvo_equations_painter/src/sampling/sampling.dart';

void main() {
  const square = Size(400, 400);
  const portraitPhone = Size(390, 844);

  List<List<Offset>> sample(
    FunctionEvaluator evaluator, {
    Size size = square,
    GraphViewport viewport = const GraphViewport(),
    FunctionSampler sampler = const FunctionSampler(),
    SamplerErrorCallback? onError,
  }) {
    return sampler.sample(
      evaluator: evaluator,
      viewport: viewport,
      size: size,
      onError: onError,
    );
  }

  /// The logical x of a screen x on [square] with the default viewport.
  double logicalX(double screenX) => (screenX - 200) / 20;

  group('FunctionSampler', () {
    test('supports value equality', () {
      expect(FunctionSampler(), FunctionSampler());
      expect(
        FunctionSampler(samplesPerPixel: 2, maxBisections: 4),
        isNot(FunctionSampler()),
      );
    });

    test('follows the scale of the y axis', () {
      final points = sample(
        (x) => 100 * x,
        viewport: GraphViewport(yScale: 0.01),
      ).single;

      expect(points.first.dy, closeTo(400, 1e-9));
      expect(points.last.dy, closeTo(0, 1e-9));
    });

    test('props are correct', () {
      expect(
        FunctionSampler(
          samplesPerPixel: 2,
          maxBisections: 3,
          suspiciousJump: 5,
        ).props,
        [2.0, 3, 5.0],
      );
    });

    test('returns nothing for an empty size', () {
      expect(sample((x) => x, size: Size.zero), isEmpty);
      expect(sample((x) => x, size: const Size(0, 100)), isEmpty);
    });

    test('samples once per pixel from edge to edge', () {
      final polylines = sample((x) => x);

      expect(polylines, hasLength(1));
      expect(polylines.single, hasLength(401));
      expect(polylines.single.first, const Offset(0, 400));
      expect(polylines.single.last, const Offset(400, 0));
    });

    test('samplesPerPixel controls the density', () {
      final polylines = sample(
        (x) => x,
        sampler: FunctionSampler(samplesPerPixel: 2),
      );

      expect(polylines.single, hasLength(801));
    });

    test('ends exactly on the right edge for fractional widths', () {
      final polylines = sample((x) => 0, size: const Size(100.5, 100));

      expect(polylines.single.last.dx, 100.5);
    });

    test('evaluates smooth functions about once per sample', () {
      var calls = 0;
      sample((x) {
        calls++;
        return x * x / 4 - 5;
      });

      expect(calls, lessThanOrEqualTo(401 * 1.1));
    });

    group('steep continuous lines', () {
      for (final slope in [100.0, 1000.0, 1e6]) {
        test('y = ${slope}x is one unbroken line', () {
          final polylines = sample(
            (x) => slope * x,
            size: portraitPhone,
          );

          expect(polylines, hasLength(1));
          final ys = polylines.single.map((point) => point.dy);
          expect(ys.reduce(math.max), closeTo(portraitPhone.height * 2, 1e-6));
          expect(ys.reduce(math.min), closeTo(-portraitPhone.height, 1e-6));
        });
      }
    });

    test('interpolates where the curve leaves the band', () {
      // y = 10x leaves the band (screen y 800) at logical x = -3.
      final polylines = sample((x) => 10 * x);

      expect(polylines.single.first.dx, closeTo(140, 1e-9));
      expect(polylines.single.first.dy, closeTo(800, 1e-9));
      expect(polylines.single.last.dy, closeTo(-400, 1e-9));
    });

    test('splits a curve that leaves and re-enters the band', () {
      final polylines = sample((x) => 100 * math.sin(x));

      expect(polylines.length, greaterThan(1));
      for (final polyline in polylines) {
        for (final point in polyline) {
          expect(point.dy, inInclusiveRange(-400 - 1e-6, 800 + 1e-6));
        }
      }
    });

    test('draws nothing for a function entirely off the band', () {
      expect(sample((x) => 1000), isEmpty);
      expect(sample((x) => -1000), isEmpty);
    });

    test('breaks tan(x) at every asymptote', () {
      final polylines = sample(math.tan);
      final asymptotes = [
        for (var k = -3; k <= 2; k++) math.pi / 2 + k * math.pi,
      ];

      expect(polylines, hasLength(asymptotes.length + 1));
      for (final polyline in polylines) {
        final from = logicalX(polyline.first.dx);
        final to = logicalX(polyline.last.dx);
        for (final asymptote in asymptotes) {
          expect(asymptote > from && asymptote < to, isFalse);
        }
      }
    });

    test('breaks 1/x when x = 0 is sampled', () {
      final polylines = sample((x) => 1 / x);

      expect(polylines, hasLength(2));
      expect(polylines.first.last.dx, lessThan(200));
      expect(polylines.last.first.dx, greaterThan(200));
    });

    test('breaks 1/x when x = 0 falls between samples', () {
      final polylines = sample(
        (x) => 1 / x,
        viewport: const GraphViewport(center: Offset(0.025, 0)),
      );

      expect(polylines, hasLength(2));
    });

    test('breaks floor(x) at every step', () {
      final polylines = sample(
        (x) => x.floorToDouble(),
        viewport: const GraphViewport(range: 2),
      );

      expect(polylines, hasLength(4));
      for (final polyline in polylines) {
        expect(polyline.map((point) => point.dy).toSet(), hasLength(1));
      }
    });

    test('breaks a steep line where it has a step', () {
      final polylines = sample((x) => x < 0.025 ? 20 * x : 20 * x + 4);

      expect(polylines, hasLength(2));
      expect(polylines.first.last.dx, 200);
      expect(polylines.last.first.dx, 201);
    });

    test('breaks where the function is undefined between samples', () {
      double withHole(double x) {
        if (x < 0.01) {
          return x;
        }
        return x > 0.02 ? x + 100 : double.nan;
      }

      final polylines = sample(withHole);

      expect(polylines, hasLength(1));
      expect(polylines.single.last.dx, 200);
    });

    test('leaves a gap at a removable discontinuity', () {
      final polylines = sample((x) => (x * x - 1) / (x - 1));

      expect(polylines, hasLength(2));
      final drawnSamples = polylines.fold(0, (sum, p) => sum + p.length);
      expect(drawnSamples, 400);
    });

    test('starts sqrt(x) where it is defined', () {
      final polylines = sample(math.sqrt);

      expect(polylines.single.first, const Offset(200, 200));
    });

    test('starts log(x) where it is defined', () {
      final polylines = sample(math.log);

      expect(polylines.single.first.dx, greaterThan(200));
    });

    test('treats infinite values as gaps', () {
      expect(sample((x) => double.infinity), isEmpty);
      expect(sample((x) => 1e308), isEmpty);
    });

    test('treats an Exception as a gap and reports it once', () {
      final errors = <Object>[];
      final polylines = sample(
        (x) => x > 0 ? throw const FormatException('nope') : x,
        onError: (error, _) => errors.add(error),
      );

      expect(polylines.single.last.dx, 200);
      expect(errors, [isA<FormatException>()]);
    });

    test('treats an Error as a gap and reports it once', () {
      final errors = <Object>[];
      final polylines = sample(
        (x) => x > 0 ? throw StateError('nope') : x,
        onError: (error, _) => errors.add(error),
      );

      expect(polylines.single.last.dx, 200);
      expect(errors, [isA<StateError>()]);
    });

    test('survives errors without a callback', () {
      expect(sample((x) => throw StateError('nope')), isEmpty);
    });

    test('bounds the work for wildly oscillating functions', () {
      var calls = 0;
      sample(
        (x) {
          calls++;
          return math.sin(1 / x);
        },
        viewport: const GraphViewport(range: 0.5),
      );

      final maxBisections = const FunctionSampler().maxBisections;
      expect(calls, lessThanOrEqualTo(401 * (maxBisections + 1)));
    });
  });

  group('FunctionSampler.sampleArea', () {
    List<List<Offset>> sampleArea(
      FunctionEvaluator evaluator, {
      double start = double.negativeInfinity,
      double end = double.infinity,
      Size size = square,
      GraphViewport viewport = const GraphViewport(),
      SamplerErrorCallback? onError,
    }) {
      return FunctionSampler().sampleArea(
        evaluator: evaluator,
        viewport: viewport,
        size: size,
        start: start,
        end: end,
        onError: onError,
      );
    }

    test('returns nothing for an empty size', () {
      expect(sampleArea((x) => x, size: Size.zero), isEmpty);
    });

    test('goes along the curve and back to the x axis', () {
      final polygon = sampleArea((x) => x + 1, start: 0, end: 5).single;

      expect(polygon.first, const Offset(200, 200));
      expect(polygon[1], const Offset(200, 180));
      expect(polygon[polygon.length - 2], const Offset(300, 80));
      expect(polygon.last, const Offset(300, 200));
    });

    test('follows the scale of the y axis', () {
      final polygon = sampleArea(
        (x) => 100 * x,
        start: 0,
        end: 5,
        viewport: const GraphViewport(yScale: 0.01),
      ).single;

      expect(polygon.first, const Offset(200, 200));
      expect(polygon[polygon.length - 2], const Offset(300, 100));
      expect(polygon.last, const Offset(300, 200));
    });

    test('ends exactly at the interval, even between two pixels', () {
      final polygon = sampleArea((x) => 1, start: 0.01, end: 1.01).single;

      expect(polygon.first.dx, closeTo(200.2, 1e-9));
      expect(polygon.last.dx, closeTo(220.2, 1e-9));
    });

    test('covers the whole graph without an interval', () {
      final polygon = sampleArea((x) => 1).single;

      expect(polygon.first.dx, 0);
      expect(polygon.last.dx, 400);
    });

    test('returns nothing for an interval that is not visible', () {
      expect(sampleArea((x) => 1, start: 20, end: 30), isEmpty);
      expect(sampleArea((x) => 1, start: -30, end: -20), isEmpty);
      expect(sampleArea((x) => 1, start: 2, end: 2), isEmpty);
    });

    test('fills up to the edges below a curve that is far away', () {
      final polygon = sampleArea((x) => 1e9, start: 0, end: 5).single;

      expect(polygon[1], const Offset(200, -400));
      expect(polygon.first.dy, 200);
    });

    test('keeps the x axis within reach when it is far away', () {
      final polygon = sampleArea(
        (x) => 5000,
        viewport: const GraphViewport(center: Offset(0, 5000)),
      ).single;

      expect(polygon.first.dy, 800);
      expect(polygon[1].dy, 200);
    });

    test('leaves a gap where the function is undefined', () {
      final errors = <Object>[];
      final polygons = sampleArea(
        (x) => x.abs() < 1 ? throw StateError('nope') : 1,
        onError: (error, _) => errors.add(error),
      );

      expect(polygons, hasLength(2));
      expect(polygons.first.last, const Offset(180, 200));
      expect(polygons.last.first, const Offset(220, 200));
      expect(errors, [isA<StateError>()]);
    });
  });
}
