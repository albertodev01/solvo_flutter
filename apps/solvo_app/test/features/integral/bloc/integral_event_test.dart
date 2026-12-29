// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/integral/integral.dart';
import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';

void main() {
  group('IntegralFieldEdited', () {
    IntegralFieldEdited build() {
      return IntegralFieldEdited(field: IntegralField.function, text: 'x');
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [IntegralField.function, 'x']);
    });
  });

  group('IntegralRuleSelected', () {
    IntegralRuleSelected build() {
      return IntegralRuleSelected(rule: IntegrationRule.midpoint);
    }

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are correct', () {
      expect(build().props, [IntegrationRule.midpoint]);
    });
  });

  group('IntegralIntervalsChanged', () {
    test('supports value equality', () {
      expect(
        IntegralIntervalsChanged(intervals: 8),
        equals(IntegralIntervalsChanged(intervals: 8)),
      );
    });

    test('props are correct', () {
      expect(IntegralIntervalsChanged(intervals: 8).props, [8]);
    });
  });

  group('IntegralSubmitted', () {
    test('supports value equality', () {
      expect(IntegralSubmitted(), equals(IntegralSubmitted()));
    });

    test('props are correct', () {
      expect(IntegralSubmitted().props, <Object?>[]);
    });
  });
}
