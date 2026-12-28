// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/polynomial/polynomial.dart';

void main() {
  group('PolynomialDegreeChanged', () {
    PolynomialDegreeChanged build() {
      return PolynomialDegreeChanged(degree: 3, isAnyDegree: true);
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [3, true]);
    });
  });

  group('PolynomialCoefficientEdited', () {
    PolynomialCoefficientEdited build() {
      return PolynomialCoefficientEdited(power: 2, text: '1/3');
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [2, '1/3']);
    });
  });

  group('PolynomialCleared', () {
    test('supports value equality', () {
      expect(PolynomialCleared(), equals(PolynomialCleared()));
    });

    test('props are correct', () {
      expect(PolynomialCleared().props, <Object?>[]);
    });
  });

  group('PolynomialSubmitted', () {
    test('supports value equality', () {
      expect(PolynomialSubmitted(), equals(PolynomialSubmitted()));
    });

    test('props are correct', () {
      expect(PolynomialSubmitted().props, <Object?>[]);
    });
  });
}
