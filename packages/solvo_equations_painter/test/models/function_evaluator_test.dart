import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_equations_painter/src/models/models.dart';

double _parabola(double x) => x * x - 3;

void main() {
  group('FunctionEvaluator', () {
    test('evaluates the function at x', () {
      double evaluate(FunctionEvaluator evaluator, double x) => evaluator(x);

      expect(evaluate(_parabola, 8), 61);
    });
  });
}
