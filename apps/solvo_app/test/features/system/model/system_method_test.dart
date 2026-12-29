import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/system/system.dart';

void main() {
  group('SystemMethod', () {
    test('has the direct methods before the iterative ones', () {
      expect(
        SystemMethod.values.map((method) => (method.label, method.isIterative)),
        [
          ('Gauss', false),
          ('LU', false),
          ('Cholesky', false),
          ('Jacobi', true),
          ('Gauss–Seidel', true),
          ('SOR', true),
        ],
      );
    });

    test('has a relaxation only for SOR', () {
      expect(
        SystemMethod.values.where((method) => method.hasRelaxation),
        [SystemMethod.sor],
      );
    });
  });
}
