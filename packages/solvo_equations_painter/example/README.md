# Example application

A simple Flutter application for trying out `solvo_equations_painter`. A panel on the left lists the plotted equations, and an `EquationsGraph` on the right draws them on an interactive Cartesian plane. Equations are picked from a list of presets (such as `x^2`, `sin(x)` or `ln(x)`) because the example has no expression parser. Each new curve takes the first theme color that no other curve is using. For adding a new equation:

 1. Add an `EquationPreset` to the `all` list inside `lib/src/models/equation_preset.dart`
 2. Add tests for its evaluator and make sure code coverage is 100%

You can run this application locally with `fvm flutter run -d chrome`, or with `fvm flutter run -d macos` on macOS.
