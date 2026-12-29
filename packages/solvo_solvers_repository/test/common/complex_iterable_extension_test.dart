import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('ComplexIterableExtension', () {
    test('finds the size of the largest value', () {
      const values = [Complex.fromReal(-4), Complex(3, -4), Complex.i()];

      expect(values.largestSize, 5);
    });
  });
}
