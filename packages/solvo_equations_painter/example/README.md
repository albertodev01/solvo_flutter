# Example application

A simple Flutter application for trying out `solvo_equations_painter`. An `EquationsGraph` fills the window, and a button opens a bottom sheet over it for adding and removing equations, up to 8. Equations are picked from a list of presets (such as `x^2`, `sin(x)` or `ln(x)`) because the example has no expression parser. Each curve has its own theme color. For adding a new equation:

 1. Add an `EquationPreset` to the `all` list inside `lib/src/models/equation_preset.dart`
 2. Add tests for its evaluator and make sure code coverage is 100%

When a Pull Request that changes `packages/solvo_equations_painter` or `packages/solvo_ui` is merged into `main`, a Flutter web build is deployed to [GitHub Pages](https://albertodev01.github.io/solvo_flutter/plot/). You can run this application locally with `fvm flutter run -d chrome`, or with `fvm flutter run -d macos` on macOS.
