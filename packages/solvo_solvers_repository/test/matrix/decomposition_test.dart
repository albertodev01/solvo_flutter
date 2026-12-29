import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('Decomposition', () {
    test('has the values in the order they are shown', () {
      expect(Decomposition.values, [
        Decomposition.lu,
        Decomposition.qr,
        Decomposition.cholesky,
        Decomposition.svd,
        Decomposition.eigen,
      ]);
    });
  });
}
