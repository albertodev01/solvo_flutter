import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_ui/src/tokens/solvo_radius.dart';

void main() {
  group('SolvoRadius', () {
    test('steps grow from r4 to rFull', () {
      const steps = [
        SolvoRadius.r4,
        SolvoRadius.r8,
        SolvoRadius.r12,
        SolvoRadius.r16,
        SolvoRadius.r24,
        SolvoRadius.rFull,
      ];

      expect(steps, orderedEquals(steps.toList()..sort()));
    });
  });

  group('SolvoBorderRadius', () {
    test('matches the SolvoRadius step of the same name', () {
      const pairs = [
        (SolvoRadius.r4, SolvoBorderRadius.r4),
        (SolvoRadius.r8, SolvoBorderRadius.r8),
        (SolvoRadius.r12, SolvoBorderRadius.r12),
        (SolvoRadius.r16, SolvoBorderRadius.r16),
        (SolvoRadius.r24, SolvoBorderRadius.r24),
        (SolvoRadius.rFull, SolvoBorderRadius.rFull),
      ];

      for (final (radius, borderRadius) in pairs) {
        expect(borderRadius, BorderRadius.circular(radius));
      }
    });
  });
}
