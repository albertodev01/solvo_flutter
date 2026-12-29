import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('PlanePoint', () {
    test('supports value equality', () {
      PlanePoint build(double x) => (x: x, y: 2);

      expect(build(1), build(1));
      expect(build(1), isNot(build(3)));
    });
  });
}
