import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('SystemMethod', () {
    test('keeps the names that are in the saved calculations', () {
      expect(SystemMethod.values.map((method) => method.name), [
        'gauss',
        'lu',
        'cholesky',
        'jacobi',
        'gaussSeidel',
        'sor',
      ]);
    });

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
