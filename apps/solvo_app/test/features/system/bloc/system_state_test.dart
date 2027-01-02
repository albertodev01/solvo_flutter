// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

import '../../../utils/systems.dart';

void main() {
  const position = (row: 1, column: 0);
  final result = solveSystem();

  SystemState build() => SystemState(
    size: 3,
    cells: {position: '2'},
    method: SystemMethod.sor,
    texts: {SystemField.relaxation: '1.5'},
    starts: {0: '4'},
    invalidCells: {position},
    invalidFields: {SystemField.tolerance},
    invalidStarts: {1},
    selectedCell: position,
    result: result,
  );

  group('SystemState', () {
    test('supports value equality', () {
      expect(SystemState(), equals(SystemState()));
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        3,
        {position: '2'},
        SystemMethod.sor,
        {SystemField.relaxation: '1.5'},
        {0: '4'},
        {position},
        {SystemField.tolerance},
        {1},
        position,
        result,
      ]);
    });

    test('copyWith without arguments returns an equal copy', () {
      expect(build().copyWith(), equals(build()));
    });

    test('copyWith replaces every field', () {
      expect(
        SystemState().copyWith(
          size: 3,
          cells: {position: '2'},
          method: SystemMethod.sor,
          texts: {SystemField.relaxation: '1.5'},
          starts: {0: '4'},
          invalidCells: {position},
          invalidFields: {SystemField.tolerance},
          invalidStarts: {1},
          selectedCell: () => position,
          result: () => result,
        ),
        build(),
      );
    });

    test('has an input with only what the form of the matrix shows', () {
      expect(
        build().matrixInput,
        SystemState(
          size: 3,
          cells: {position: '2'},
          invalidCells: {position},
          selectedCell: position,
        ),
      );
    });

    test('has an input with only what the form of the method shows', () {
      expect(
        build().methodInput,
        SystemState(
          size: 3,
          method: SystemMethod.sor,
          texts: {SystemField.relaxation: '1.5'},
          starts: {0: '4'},
          invalidFields: {SystemField.tolerance},
          invalidStarts: {1},
        ),
      );
    });

    test('copyWith can remove the selected cell and the result', () {
      final state = build().copyWith(
        selectedCell: () => null,
        result: () => null,
      );

      expect(state.selectedCell, isNull);
      expect(state.result, isNull);
    });

    test('has the known values in the same column with every size', () {
      expect(SystemState().positions, [
        (row: 0, column: 0),
        (row: 0, column: 1),
        (row: 0, column: SystemState.knownColumn),
        (row: 1, column: 0),
        (row: 1, column: 1),
        (row: 1, column: SystemState.knownColumn),
      ]);

      for (
        var size = SystemState.minSize;
        size <= SystemState.maxSize;
        size++
      ) {
        final positions = SystemState(size: size).positions;

        expect(positions.toSet(), hasLength(size * (size + 1)));
        expect(positions.last, (
          row: size - 1,
          column: SystemState.knownColumn,
        ));
      }
    });

    test('has an empty text for a field that is missing', () {
      expect(SystemState().textOf(SystemField.maxSteps), '50');
      expect(build().textOf(SystemField.maxSteps), '');
    });

    test('writes the settings only when the method needs them', () {
      const cells = {
        (row: 0, column: 0): '1/2',
        (row: 1, column: SystemState.knownColumn): '2,5',
      };
      final state = SystemState(cells: cells, starts: {1: '3'});

      expect(state.toParameters(), {
        'size': '2',
        'cells': '1/2;;;;;2,5',
        'method': 'gauss',
      });
      expect(state.copyWith(method: SystemMethod.jacobi).toParameters(), {
        'size': '2',
        'cells': '1/2;;;;;2,5',
        'method': 'jacobi',
        'tol': '1e-10',
        'n': '50',
        'x0': ';3',
      });
      expect(
        state.copyWith(method: SystemMethod.sor).toParameters(),
        containsPair('w', '1.1'),
      );
    });

    test('reads what it wrote', () {
      for (final method in SystemMethod.values) {
        final state = SystemState(
          size: 3,
          cells: const {
            (row: 0, column: 0): '1',
            (row: 2, column: SystemState.knownColumn): '9',
          },
          method: method,
          starts: method.isIterative ? const {2: '7'} : const {},
        );

        expect(SystemState.tryFromParameters(state.toParameters()), state);
      }
    });

    test('ignores the parameters that do not make sense', () {
      final state = SystemState.tryFromParameters(const {
        'size': '2',
        'cells': '1;2;3;4;5;6;7;8',
        'method': 'magic',
        'x0': '1;2;3',
      });

      expect(state?.cells.values, ['1', '2', '3', '4', '5', '6']);
      expect(state?.method, SystemMethod.gauss);
      expect(state?.starts, {0: '1', 1: '2'});
      expect(state?.texts, SystemState().texts);
    });

    test('is null without a valid size or cells', () {
      for (final parameters in const [
        <String, String>{},
        {'size': '2'},
        {'cells': '1'},
        {'size': '1', 'cells': '1'},
        {'size': '6', 'cells': '1'},
        {'size': 'x', 'cells': '1'},
      ]) {
        expect(SystemState.tryFromParameters(parameters), isNull);
      }
    });
  });
}
