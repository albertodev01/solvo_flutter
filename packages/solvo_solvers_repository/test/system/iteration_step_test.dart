// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  const third = Complex.fromReal(1 / 3);
  const two = Complex.fromReal(2);

  IterationStep build() => IterationStep(values: [third, two], change: 0.0123);

  group('IterationStep', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        [third, two],
        0.0123,
      ]);
    });

    test('formats the values', () {
      expect(build().formatValues(), ['0.333333', '2']);
      expect(build().formatValues(digits: 3), ['0.333', '2']);
    });

    test('leaves out the part that is too small to matter', () {
      final step = IterationStep(
        values: [
          Complex(1 / 3, -2),
          Complex(1, 1e-9),
          Complex(1e-9, 1),
          Complex.fromReal(1e-9),
        ],
      );

      expect(step.formatValues(), ['0.333333-2i', '1', 'i', '1×10⁻⁹']);
    });

    test('formats the change, which is missing before the first step', () {
      expect(build().changeText, '0.012');
      expect(IterationStep(values: [Complex.zero()]).changeText, '—');
    });
  });
}
