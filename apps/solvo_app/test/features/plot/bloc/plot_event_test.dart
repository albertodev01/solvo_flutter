// Constants are canonicalized, which would hide a broken equality.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/plot/plot.dart';

void main() {
  group('PlotFunctionAdded', () {
    test('supports value equality', () {
      expect(
        PlotFunctionAdded(text: 'x'),
        equals(PlotFunctionAdded(text: 'x')),
      );
    });

    test('props are correct', () {
      expect(PlotFunctionAdded().props, ['']);
      expect(PlotFunctionAdded(text: 'x').props, ['x']);
    });
  });

  group('PlotFunctionEdited', () {
    test('supports value equality', () {
      expect(
        PlotFunctionEdited(id: 1, text: 'x'),
        equals(PlotFunctionEdited(id: 1, text: 'x')),
      );
    });

    test('props are correct', () {
      expect(PlotFunctionEdited(id: 1, text: 'x').props, [1, 'x']);
    });
  });

  group('PlotFunctionVisibilityToggled', () {
    test('supports value equality', () {
      expect(
        PlotFunctionVisibilityToggled(id: 1),
        equals(PlotFunctionVisibilityToggled(id: 1)),
      );
    });

    test('props are correct', () {
      expect(PlotFunctionVisibilityToggled(id: 1).props, [1]);
    });
  });

  group('PlotFunctionRemoved', () {
    test('supports value equality', () {
      expect(PlotFunctionRemoved(id: 1), equals(PlotFunctionRemoved(id: 1)));
    });

    test('props are correct', () {
      expect(PlotFunctionRemoved(id: 1).props, [1]);
    });
  });

  group('PlotEmptyFunctionsRemoved', () {
    test('supports value equality', () {
      expect(
        PlotEmptyFunctionsRemoved(),
        equals(PlotEmptyFunctionsRemoved()),
      );
    });

    test('props are correct', () {
      expect(PlotEmptyFunctionsRemoved().props, isEmpty);
    });
  });

  group('PlotTapped', () {
    test('supports value equality', () {
      expect(
        PlotTapped(position: Offset(1, 2), tolerance: 0.5),
        equals(PlotTapped(position: Offset(1, 2), tolerance: 0.5)),
      );
    });

    test('props are correct', () {
      expect(PlotTapped(position: Offset(1, 2), tolerance: 0.5).props, [
        Offset(1, 2),
        0.5,
      ]);
    });
  });
}
