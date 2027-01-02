import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/plot/plot.dart';

void main() {
  final sine = PlotFunction(id: 0, text: 'sin(x)', colorIndex: 0);
  final line = PlotFunction(id: 1, text: 'x', colorIndex: 1);
  const trace = PlotTrace(
    functionId: 0,
    colorIndex: 0,
    position: Offset.zero,
  );

  group('PlotBloc', () {
    test('starts empty', () {
      expect(PlotBloc().state, const PlotState());
    });

    blocTest<PlotBloc, PlotState>(
      'adds functions with a new identifier and color',
      build: PlotBloc.new,
      act: (bloc) => bloc
        ..add(const PlotFunctionAdded(text: 'sin(x)'))
        ..add(const PlotFunctionAdded()),
      expect: () => [
        PlotState(functions: [sine], nextId: 1),
        PlotState(
          functions: [
            sine,
            PlotFunction(id: 1, text: '', colorIndex: 1),
          ],
          nextId: 2,
        ),
      ],
    );

    blocTest<PlotBloc, PlotState>(
      'reuses the color of a removed function but not its identifier',
      build: PlotBloc.new,
      seed: () => PlotState(functions: [sine], nextId: 1),
      act: (bloc) => bloc
        ..add(const PlotFunctionRemoved(id: 0))
        ..add(const PlotFunctionAdded(text: 'x')),
      expect: () => [
        const PlotState(nextId: 1),
        PlotState(
          functions: [PlotFunction(id: 1, text: 'x', colorIndex: 0)],
          nextId: 2,
        ),
      ],
    );

    blocTest<PlotBloc, PlotState>(
      'stops adding functions when every color is taken',
      build: PlotBloc.new,
      act: (bloc) {
        for (var i = 0; i < PlotFunction.maxCount + 2; i++) {
          bloc.add(const PlotFunctionAdded(text: 'x'));
        }
      },
      verify: (bloc) {
        expect(
          bloc.state.functions.map((function) => function.colorIndex),
          [0, 1, 2, 3, 4, 5, 6, 7],
        );
        expect(bloc.state.nextId, PlotFunction.maxCount);
      },
    );

    blocTest<PlotBloc, PlotState>(
      'edits only the given function',
      build: PlotBloc.new,
      seed: () => PlotState(functions: [sine, line]),
      act: (bloc) => bloc.add(const PlotFunctionEdited(id: 1, text: '2x')),
      expect: () => [
        PlotState(functions: [sine, line.withText('2x')]),
      ],
    );

    blocTest<PlotBloc, PlotState>(
      'removes only the functions without any text',
      build: PlotBloc.new,
      seed: () => PlotState(
        functions: [
          sine,
          PlotFunction(id: 2, text: ' ', colorIndex: 2),
          PlotFunction(id: 3, text: 'foo(', colorIndex: 3),
        ],
        trace: trace,
      ),
      act: (bloc) => bloc
        ..add(const PlotEmptyFunctionsRemoved())
        ..add(const PlotEmptyFunctionsRemoved()),
      expect: () => [
        PlotState(
          functions: [
            sine,
            PlotFunction(id: 3, text: 'foo(', colorIndex: 3),
          ],
          trace: trace,
        ),
      ],
    );

    blocTest<PlotBloc, PlotState>(
      'hides and shows a function',
      build: PlotBloc.new,
      seed: () => PlotState(functions: [sine]),
      act: (bloc) => bloc
        ..add(const PlotFunctionVisibilityToggled(id: 0))
        ..add(const PlotFunctionVisibilityToggled(id: 0)),
      expect: () => [
        PlotState(functions: [sine.withVisibility(isVisible: false)]),
        PlotState(functions: [sine]),
      ],
    );

    blocTest<PlotBloc, PlotState>(
      'traces the tapped curve until a tap away from every curve',
      build: PlotBloc.new,
      seed: () => PlotState(functions: [sine]),
      act: (bloc) => bloc
        ..add(const PlotTapped(position: Offset.zero, tolerance: 0.5))
        ..add(const PlotTapped(position: Offset(0, 5), tolerance: 0.5)),
      expect: () => [
        PlotState(functions: [sine], trace: trace),
        PlotState(functions: [sine]),
      ],
    );

    blocTest<PlotBloc, PlotState>(
      'keeps the trace when another function changes',
      build: PlotBloc.new,
      seed: () => PlotState(functions: [sine, line], trace: trace),
      act: (bloc) => bloc.add(const PlotFunctionRemoved(id: 1)),
      expect: () => [
        PlotState(functions: [sine], trace: trace),
      ],
    );

    for (final event in const [
      PlotFunctionEdited(id: 0, text: 'cos(x)'),
      PlotFunctionVisibilityToggled(id: 0),
      PlotFunctionRemoved(id: 0),
    ]) {
      blocTest<PlotBloc, PlotState>(
        'removes the trace of a changed function (${event.runtimeType})',
        build: PlotBloc.new,
        seed: () => PlotState(functions: [sine], trace: trace),
        act: (bloc) => bloc.add(event),
        verify: (bloc) => expect(bloc.state.trace, isNull),
      );
    }
  });
}
