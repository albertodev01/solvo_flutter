import 'package:equations/equations.dart' show Complex;
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('ComplexExtension', () {
    test('leaves out the parts that are zero', () {
      expect(const Complex(2, 0).format(), '2');
      expect(const Complex(0, 1).format(), 'i');
      expect(const Complex(0, -1).format(), '-i');
      expect(const Complex(0, 2.5).format(), '2.5i');
    });

    test('joins both parts with the sign of the second', () {
      expect(const Complex(-1, 2).format(), '-1 + 2i');
      expect(const Complex(0.5, -1).format(), '0.5 - i');
    });

    test('has no spaces when compact', () {
      expect(const Complex(3, 2).format(compact: true), '3+2i');
      expect(const Complex(-1, -0.5).format(compact: true), '-1-0.5i');
    });

    test('knows when no part is zero', () {
      expect(const Complex(1, 2).hasTwoParts, isTrue);
      expect(const Complex(1, 0).hasTwoParts, isFalse);
      expect(const Complex(0, 2).hasTwoParts, isFalse);
    });

    test('removes each part that is not larger than the noise', () {
      expect(const Complex(1, 1e-9).withoutNoise(1e-8), const Complex(1, 0));
      expect(const Complex(-1e-9, 2).withoutNoise(1e-8), const Complex(0, 2));
      expect(const Complex(1, 2).withoutNoise(1), const Complex(0, 2));
    });

    test('rounds both parts to the given digits', () {
      expect(const Complex(1 / 3, 2 / 3).format(digits: 3), '0.333 + 0.667i');
    });
  });
}
