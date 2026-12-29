import 'package:equations/equations.dart' show Complex;
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';

import '../../../utils/systems.dart';

void main() {
  group('LinearSystem', () {
    test('supports value equality', () {
      expect(createSystem(), createSystem());
      expect(createSystem(), isNot(createSystem(symmetricRows)));
    });

    test('props are correct', () {
      final system = createSystem();

      expect(system.props, [system.coefficients, system.knownValues]);
    });

    test('has the coefficients as a matrix', () {
      final LinearSystem(:size, :matrix) = createSystem();

      expect(size, 2);
      expect(matrix.flattenData, const [
        Complex.fromReal(2),
        Complex.fromReal(1),
        Complex.fromReal(1),
        Complex.fromReal(-1),
      ]);
    });

    test('is real only when also the known values are', () {
      expect(createSystem().isReal, isTrue);
      for (final rows in [
        [
          ['2', 'i', '5'],
          ['1', '-1', '1'],
        ],
        [
          ['2', '1', '5'],
          ['1', '-1', '1+i'],
        ],
      ]) {
        expect(createSystem(rows).isReal, isFalse);
      }
    });

    test('describes the equations', () {
      expect(createSystem().equations, ['2x₁ + x₂ = 5', 'x₁ - x₂ = 1']);
      expect(createSystem().label, '[2, 1 | 5; 1, -1 | 1]');
    });
  });
}
