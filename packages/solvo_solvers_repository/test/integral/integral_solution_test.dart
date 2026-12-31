// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_solvers_repository/solvo_solvers_repository.dart';
import 'package:test/test.dart';

void main() {
  final integral = DefiniteIntegral(
    evaluator: ExpressionEvaluator('x'),
    lower: 0,
    upper: 2,
    functionLabel: 'x',
    lowerLabel: '0',
    upperLabel: '2',
  );

  IntegralSolution build([
    Map<IntegrationRule, double> values = const {
      IntegrationRule.simpson: 3.14159427683,
      IntegrationRule.midpoint: 3.14285465701,
      IntegrationRule.trapezoid: 3.13906895091,
      IntegrationRule.adaptive: 3.14159427683 + 1e-15,
    },
    Set<IntegrationRule> reliableRules = const {IntegrationRule.simpson},
  ]) => IntegralSolution(
    integral: integral,
    intervals: 32,
    values: values,
    reliableRules: reliableRules,
    noise: 1e-14,
    bounds: PlaneBounds(left: 0, right: 2, bottom: 0, top: 2),
  );

  group('IntegralSolution', () {
    test('supports value equality', () {
      expect(build(), equals(build()));
      expect(build(), isNot(build(const {})));
      expect(build(const {}), isNot(build(const {}, const {})));
    });

    test('props are correct', () {
      expect(build(const {IntegrationRule.simpson: 2}).props, [
        integral,
        32,
        {IntegrationRule.simpson: 2.0},
        {IntegrationRule.simpson},
        1e-14,
        PlaneBounds(left: 0, right: 2, bottom: 0, top: 2),
      ]);
    });

    test('formats the values', () {
      expect(build().valueOf(IntegrationRule.simpson), '3.1415942768');
      expect(build().resultOf(IntegrationRule.simpson), '≈ 3.1415942768');
    });

    test('formats the gaps with their sign', () {
      const reference = IntegrationRule.simpson;

      expect(
        build().gapOf(IntegrationRule.midpoint, reference: reference),
        '+0.00126',
      );
      expect(
        build().gapOf(IntegrationRule.trapezoid, reference: reference),
        '-0.00253',
      );
    });

    test('has no gap for rounding errors and for the same rule', () {
      const reference = IntegrationRule.simpson;

      expect(
        build().gapOf(IntegrationRule.adaptive, reference: reference),
        '0',
      );
      expect(build().gapOf(reference, reference: reference), '—');
    });

    test('has a dash in place of what a rule did not find', () {
      final solution = build(const {IntegrationRule.midpoint: 1});

      expect(solution.valueOf(IntegrationRule.simpson), '—');
      expect(solution.resultOf(IntegrationRule.simpson), '—');
      expect(
        solution.gapOf(
          IntegrationRule.simpson,
          reference: IntegrationRule.midpoint,
        ),
        '—',
      );
      expect(
        solution.gapOf(
          IntegrationRule.midpoint,
          reference: IntegrationRule.simpson,
        ),
        '—',
      );
    });

    test('is reliable only for some rules', () {
      expect(build().isReliableFor(IntegrationRule.simpson), isTrue);
      expect(build().isReliableFor(IntegrationRule.midpoint), isFalse);
    });
  });
}
