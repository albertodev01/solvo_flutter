// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors
// ignore_for_file: prefer_const_literals_to_create_immutables

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  IterationSettings build() => IterationSettings(
    starts: [1, 2],
    relaxation: 1.1,
    tolerance: 1e-6,
    maxSteps: 20,
  );

  group('IterationSettings', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [
        [1, 2],
        1.1,
        1e-6,
        20,
      ]);
    });

    test('only accepts a relaxation between 0 and 2', () {
      expect(IterationSettings.parseRelaxation('1,5'), 1.5);
      for (final text in ['', '0', '2', '-1', 'x']) {
        expect(
          IterationSettings.parseRelaxation(text),
          isNull,
          reason: text,
        );
      }
    });
  });
}
