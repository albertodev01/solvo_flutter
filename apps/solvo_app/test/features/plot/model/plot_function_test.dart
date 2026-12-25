import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/plot/plot.dart';

void main() {
  PlotFunction create(String text) {
    return PlotFunction(id: 1, text: text, colorIndex: 2);
  }

  group('PlotFunction', () {
    test('has a curve when the text is valid', () {
      final function = create('x + 1');

      expect(function.evaluator?.evaluate(1), 2);
      expect(function.isDrawn, isTrue);
      expect(function.isInvalid, isFalse);
    });

    test('is invalid when the text cannot be read', () {
      final function = create('foo(');

      expect(function.evaluator, isNull);
      expect(function.isDrawn, isFalse);
      expect(function.isInvalid, isTrue);
    });

    test('is neither drawn nor invalid when empty', () {
      final function = create(' ');

      expect(function.isDrawn, isFalse);
      expect(function.isInvalid, isFalse);
    });

    test('withText changes only the text', () {
      final hidden = create('x').withVisibility(isVisible: false);

      expect(
        hidden.withText('2x'),
        PlotFunction(id: 1, text: '2x', colorIndex: 2, isVisible: false),
      );
    });

    test('withVisibility keeps the same evaluator', () {
      final function = create('x');
      final hidden = function.withVisibility(isVisible: false);

      expect(hidden.isDrawn, isFalse);
      expect(hidden.evaluator, same(function.evaluator));
      expect(hidden.withVisibility(isVisible: true), function);
    });

    test('supports value equality', () {
      expect(create('x'), equals(create('x')));
      expect(create('x').props, [1, 'x', 2, true]);
    });
  });
}
