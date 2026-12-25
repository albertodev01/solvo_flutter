// Constants are canonicalized, which would hide a broken equality.
// ignore_for_file: prefer_const_constructors

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/plot/plot.dart';

void main() {
  final line = PlotFunction(id: 1, text: 'x', colorIndex: 1);
  final constant = PlotFunction(id: 2, text: '3', colorIndex: 2);

  PlotTrace? nearest(
    List<PlotFunction> functions,
    Offset target, {
    double tolerance = 1,
  }) {
    return PlotTrace.nearest(
      functions: functions,
      target: target,
      tolerance: tolerance,
    );
  }

  group('PlotTrace', () {
    test('supports value equality', () {
      PlotTrace create() => PlotTrace(
        functionId: 1,
        colorIndex: 2,
        position: Offset(3, 4),
      );

      expect(create(), equals(create()));
      expect(create().props, [1, 2, Offset(3, 4)]);
    });

    test('has a label with rounded coordinates', () {
      final trace = PlotTrace(
        functionId: 0,
        colorIndex: 0,
        position: Offset(math.pi / 2, -1),
      );

      expect(trace.label, '(1.571 ; -1)');
    });

    test('finds the closest curve', () {
      final functions = [line, constant];

      expect(nearest(functions, Offset(0, 0.2))?.functionId, 1);
      expect(
        nearest(functions, Offset(0, 2.8)),
        PlotTrace(functionId: 2, colorIndex: 2, position: Offset(0, 3)),
      );
    });

    test('finds a steep curve next to the target', () {
      final steep = PlotFunction(id: 0, text: '1000x', colorIndex: 0);
      final trace = nearest([steep], Offset(0.25, 0));

      expect(trace?.position, Offset.zero);
    });

    test('is null when every curve is too far', () {
      expect(nearest([constant], Offset.zero), isNull);
      expect(nearest([], Offset.zero), isNull);
    });

    test('ignores hidden, invalid and undefined functions', () {
      final functions = [
        line.withVisibility(isVisible: false),
        PlotFunction(id: 3, text: 'foo(', colorIndex: 3),
        PlotFunction(id: 4, text: 'ln(x)', colorIndex: 4),
      ];

      expect(nearest(functions, Offset(-5, -5)), isNull);
    });
  });
}
