// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/nonlinear/nonlinear.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  group('NonlinearFieldEdited', () {
    NonlinearFieldEdited build() {
      return NonlinearFieldEdited(field: NonlinearField.function, text: 'x');
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [NonlinearField.function, 'x']);
    });
  });

  group('NonlinearMethodSelected', () {
    NonlinearMethodSelected build() {
      return NonlinearMethodSelected(method: RootMethod.brent);
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [RootMethod.brent]);
    });
  });

  group('NonlinearSubmitted', () {
    test('supports value equality', () {
      expect(NonlinearSubmitted(), equals(NonlinearSubmitted()));
    });

    test('props are correct', () {
      expect(NonlinearSubmitted().props, <Object?>[]);
    });
  });
}
