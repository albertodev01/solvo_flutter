import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  group('StringExtension', () {
    test('toExpression keeps what is already valid', () {
      expect('2e^(-x^2)'.toExpression(), '2e^(-x^2)');
      expect('0.5x + 1.25'.toExpression(), '0.5x + 1.25');
    });

    test('toExpression removes the spaces around the text', () {
      expect(' x + 1 '.toExpression(), 'x + 1');
    });

    test('toExpression replaces typographic signs', () {
      expect('x – 1'.toExpression(), 'x - 1');
      expect('2×x·3 ÷ 4'.toExpression(), '2*x*3 / 4');
    });

    test('toExpression completes decimals', () {
      expect('.5x + .25'.toExpression(), '0.5x + 0.25');
      expect('1,5x'.toExpression(), '1.5x');
    });

    test('toExpression replaces the bars of absolute values', () {
      expect('2|x - 1| + |x|'.toExpression(), '2abs(x - 1) + abs(x)');
      expect('|x'.toExpression(), '|x');
    });
  });
}
