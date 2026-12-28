// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:equations/equations.dart' show Complex;
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';

void main() {
  PolynomialRoot build() => PolynomialRoot(
    value: Complex(0.5, 0.8660254037844386),
    index: 3,
    multiplicity: 2,
  );

  group('PolynomialRoot', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [Complex(0.5, 0.8660254037844386), 3, 2]);
    });

    test('has its name before the value', () {
      expect(build().text, 'x₃ = 0.5 + 0.8660254038i');
      expect(build().shortText, 'x₃ = 0.5 + 0.866025i');
    });

    test('says how many times it appears', () {
      final single = PolynomialRoot(value: Complex(-2, 0), index: 1);

      expect(build().multiplicityText, '×2');
      expect(build().summary, '0.5 + 0.866025i (×2)');
      expect(single.summary, '-2');
    });

    test('is real without an imaginary part', () {
      expect(build().isReal, isFalse);
      expect(PolynomialRoot(value: Complex(1, 0), index: 1).isReal, isTrue);
    });
  });
}
