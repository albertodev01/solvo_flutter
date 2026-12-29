import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('RootMethod', () {
    test('keeps the names that are in the saved calculations', () {
      expect(RootMethod.values.map((method) => method.name), [
        'newton',
        'secant',
        'steffensen',
        'bisection',
        'brent',
        'regulaFalsi',
        'chords',
        'ridders',
      ]);
    });

    test('has two starting points in every interval', () {
      for (final method in RootMethod.values) {
        expect(method.hasTwoStarts, method.startNames.length == 2);
        if (method.needsInterval) {
          expect(method.startNames, ['a', 'b']);
        }
      }
    });
  });
}
