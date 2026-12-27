import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';

void main() {
  group('RootGuess', () {
    test('supports value equality', () {
      RootGuess build(int index) => (index: index, x: 1, y: 2);

      expect(build(0), build(0));
      expect(build(0), isNot(build(1)));
    });
  });
}
