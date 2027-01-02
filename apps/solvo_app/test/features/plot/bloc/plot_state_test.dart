// Constants are canonicalized, which would hide a broken equality.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/plot/plot.dart';

void main() {
  final functions = [PlotFunction(id: 0, text: 'x', colorIndex: 0)];
  final trace = PlotTrace(
    functionId: 0,
    colorIndex: 0,
    position: Offset(1, 1),
  );

  group('PlotState', () {
    test('supports value equality', () {
      expect(PlotState(), equals(PlotState()));
      expect(
        PlotState(functions: functions, nextId: 1, trace: trace),
        equals(PlotState(functions: [...functions], nextId: 1, trace: trace)),
      );
    });

    test('props are correct', () {
      expect(PlotState(functions: functions, nextId: 1, trace: trace).props, [
        functions,
        1,
        trace,
      ]);
    });

    test('is full when it has the most functions', () {
      List<PlotFunction> create(int count) => List.generate(
        count,
        (index) => PlotFunction(id: index, text: 'x', colorIndex: index),
      );

      expect(
        PlotState(functions: create(PlotFunction.maxCount - 1)).isFull,
        isFalse,
      );
      expect(
        PlotState(functions: create(PlotFunction.maxCount)).isFull,
        isTrue,
      );
    });

    test('copyWith without arguments returns an equal copy', () {
      final state = PlotState(functions: functions, nextId: 1, trace: trace);

      expect(state.copyWith(), equals(state));
    });

    test('copyWith replaces every field', () {
      final state = PlotState().copyWith(
        functions: functions,
        nextId: 1,
        trace: () => trace,
      );

      expect(state.functions, functions);
      expect(state.nextId, 1);
      expect(state.trace, trace);
      expect(state.copyWith(trace: () => null).trace, isNull);
    });
  });
}
