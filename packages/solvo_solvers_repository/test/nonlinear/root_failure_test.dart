import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  group('RootFailure', () {
    test('has every reason why there may be no root', () {
      expect(RootFailure.values, [
        RootFailure.sameSign,
        RootFailure.stopped,
        RootFailure.outOfSteps,
        RootFailure.notZero,
      ]);
    });
  });
}
