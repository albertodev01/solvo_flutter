# Solvo Solvers Repository

The calculations of the Solvo application, on top of the [equations](https://pub.dev/packages/equations) package. It is a Dart package with no user interface: `solvo_app` reads what the user types, passes it to a solver and shows the result.

```dart
final integral = DefiniteIntegral.tryParse(
  functionText: 'x * sin(x)',
  lowerText: '0',
  upperText: 'pi',
);

if (integral != null) {
  final solution = const IntegralSolver().solve(integral, intervals: 32);

  solution.resultOf(IntegrationRule.simpson); // ≈ 3.1415942768
  solution.bounds; // The part of the plane with the area
}
```

The solvers remove rounding errors and notice results that can't be trusted. Results have the values, which aren't rounded, and getters that format them, because numbers are written in the same way in every language: `PolynomialSolution` has a `discriminant` and a `discriminantText`. There are no translated words: the application adds them for the values of the enums.

> The names of the values of `IntegrationRule`, `RootMethod` and `SystemMethod` are in the calculations saved on the device: changing one loses the choice of the user.
