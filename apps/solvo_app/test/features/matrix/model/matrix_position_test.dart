import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/matrix/matrix.dart';

void main() {
  group('MatrixPosition', () {
    test('is equal to another one with the same row and column', () {
      MatrixPosition build() => (row: 0, column: 1);

      expect(build(), build());
      expect(build(), isNot((row: 1, column: 0)));
    });
  });
}
