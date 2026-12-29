// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  const zero = Complex.zero();
  const one = Complex.fromReal(1);
  const third = Complex.fromReal(1 / 3);

  MatrixFactor build([
    List<List<Complex>> values = const [
      [one, zero],
      [third, one],
    ],
  ]) => MatrixFactor(name: 'L', values: values, isAugmented: true);

  List<List<String>> textsOf(List<List<Complex>> values) {
    return MatrixFactor(name: 'L', values: values).texts;
  }

  group('MatrixFactor', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
      expect(
        build(),
        isNot(
          build([
            [one, zero],
          ]),
        ),
      );
    });

    test('props are correct', () {
      expect(build().props, [
        'L',
        [
          [one, zero],
          [third, one],
        ],
        true,
      ]);
    });

    test('formats the values without the rounding errors', () {
      final values = [
        [third, Complex(2, 1e-17)],
        [Complex.fromReal(1e-15), one],
      ];

      expect(textsOf(values), [
        ['0.33333', '2'],
        ['0', '1'],
      ]);
    });

    test('has fewer digits when some of the values are complex', () {
      expect(
        textsOf([
          [third, Complex(2, 1)],
        ]),
        [
          ['0.333', '2+i'],
        ],
      );
    });

    test('formats the known values on their own', () {
      final values = [
        [Complex.fromReal(1e20), one],
        [zero, third],
      ];

      expect(build(values).texts, [
        ['1×10²⁰', '1'],
        ['0', '0.33333'],
      ]);
      expect(textsOf(values).last.last, '0');
    });
  });
}
