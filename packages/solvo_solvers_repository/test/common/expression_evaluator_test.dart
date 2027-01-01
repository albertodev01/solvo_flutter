// Constants are canonicalized, which would hide a broken equality.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('ExpressionEvaluator', () {
    test('evaluates the expression', () {
      expect(ExpressionEvaluator('x^2').evaluate(3), 9);
    });

    test('is not finite where the function is undefined', () {
      expect(ExpressionEvaluator('ln(x)').evaluate(-1), isNaN);
      expect(ExpressionEvaluator('1/x').evaluate(0), double.infinity);
    });

    test('tryParse reads the functions of the design', () {
      expect(ExpressionEvaluator.tryParse('sin(x)')?.evaluate(0), 0);
      expect(ExpressionEvaluator.tryParse('x^2/4 - 1')?.evaluate(4), 3);
      expect(ExpressionEvaluator.tryParse('2e^(-x^2)')?.evaluate(0), 2);
      expect(ExpressionEvaluator.tryParse('ln(x)')?.evaluate(1), 0);
    });

    test('tryParse cleans up the text first', () {
      expect(ExpressionEvaluator.tryParse('2|x – 1|')?.evaluate(-1), 4);
      expect(ExpressionEvaluator.tryParse('-x × 2 ÷ 4')?.evaluate(2), -1);
      expect(ExpressionEvaluator.tryParse('1,5x + .5')?.evaluate(2), 3.5);
    });

    test('tryParse returns null when the text is not a function of x', () {
      for (final text in ['', ' ', 'foo(', 'y + 1', 'sin(', '|x', '2 3']) {
        expect(ExpressionEvaluator.tryParse(text), isNull, reason: text);
      }
    });

    test('tryParse returns null when the text is too long', () {
      final longest = 'x${'+x' * ((maxExpressionLength - 1) ~/ 2)}';
      expect(ExpressionEvaluator.tryParse(longest), isNotNull);

      for (final text in ['$longest+x', '${'(' * 20000}x${')' * 20000}']) {
        expect(ExpressionEvaluator.tryParse(text), isNull);
      }
    });

    test('supports value equality', () {
      expect(ExpressionEvaluator('x'), equals(ExpressionEvaluator('x')));
      expect(ExpressionEvaluator('x').props, ['x']);
    });
  });
}
