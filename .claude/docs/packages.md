# Packages

6 workspace packages in `packages/`, two of which have an example app. For
the full edge list see [dependency-graph.md](dependency-graph.md).

Layers, from the bottom up:

- **design system** — theme, tokens, and shared widgets
- **feature UI** — self-contained widgets for a specific feature, such as
  plotting functions
- **data** — repositories and calculations, without any user interface
- **tooling** — developer and CI tooling

## Design system

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_ui` | design system | Theme (`SolvoTheme`, `SolvoColors`, Nunito font bundled in `assets/fonts/`), design tokens (`SolvoPalette`, `SolvoSpacing`, `SolvoRadius`, `SolvoBorderRadius`, `SolvoDurations`, `SolvoCurves`), `BuildContext` theme extensions, shared widgets (`SolvoButton`, `SolvoChip`, `SolvoCompactTextField`, `SolvoFeedback`, `SolvoLoadingIndicator`, `SolvoMatrixFrame`, `SolvoNote`, `SolvoSectionCard`, `SolvoSegmentedControl`, `SolvoTextField`, `SolvoToggle`, `SolvoValueTile`), and `SolvoIcons`, which renders the SVGs in `assets/svg/` (logo, tool and navigation icons) through `flutter_svg`. Has a showcase example app under `example/`, deployed to GitHub Pages. Goldens use the tolerant comparator from `solvo_test_utils`. | `solvo_test_utils` (dev) |

## Feature UI

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_equations_painter` | feature UI | Interactive Cartesian plane that plots functions, colors the area between a curve and the x axis, marks points and draws dashed or solid guides (`EquationsGraph`, `EquationsGraphControls`, `EquationsGraphController`, `GraphFunction`, `GraphGuide`, `GraphPoint`, `GraphViewport`, `FunctionSampler`, `EquationsGraphStyle`). Pan, pinch and wheel zoom; detects discontinuities; repaints through a `ValueListenable` without rebuilding. Has an example app under `example/`. Goldens live in `test/golden/` and their test file stays at the root of `test/` so paths resolve under `solvo_test_optimizer`. Goldens use the tolerant comparator from `solvo_test_utils`. | `solvo_test_utils` (dev) |

## Data

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_history_repository` | data | Dart package that keeps the 10 most recent calculations and saves them on the device (`HistoryRepository`, `HistoryEntry`), in the `Storage` of `hydrated_bloc`. An entry only has strings: the tool, the input and the result as shown to the user, and the parameters to repeat the calculation. The same input in the same tool replaces the old entry, and saved entries that can't be read are skipped. | — |
| `solvo_solvers_repository` | data | Dart package with the calculations, on top of `equations`. `common/` reads and formats numbers and expressions (`ExpressionEvaluator`, the extensions on `String`, `double`, `int`, `Complex` and `Matrix`) and has `MatrixFactor`, and `PlanePoint` and `PlaneBounds` for the graphs. `integral/` has `IntegralSolver`, `DefiniteIntegral`, `IntegralSolution` and `IntegrationRule`; `nonlinear/` has `NonlinearSolver`, `NonlinearEquation`, `NonlinearSolution`, `RootMethod` and `RootFailure`; `polynomial/` has `PolynomialSolver`, `PolynomialSolution`, `PolynomialRoot`, `PolynomialPlot` and the functions that write a polynomial; `matrix/` has `MatrixAnalyzer`, `MatrixAnalysis` and `Decomposition`; `system/` has `LinearSystemSolver`, `LinearSystem`, `SystemMethod`, `SystemResult`, `SystemWork` and `SystemPlot`. It exports `Complex` from `equations`. Results store the values, which aren't rounded, and calculate their texts from them: `discriminant` and `discriminantText`. In matrices, only the texts hide the rounding errors. No Flutter, `dart:ui` or localized strings. The names of the values of `IntegrationRule`, `RootMethod` and `SystemMethod` are in saved calculations and must not change. | — |

## Tooling

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_test_optimizer` | tooling | Concatenates every `*_test.dart` under `test/` into one generated entry point so CI runners finish faster. This is what `melos run test-*` invokes. | — |
| `solvo_test_utils` | tooling | Shared test helpers, added only under `dev_dependencies`. `TolerantGoldenFileComparator` passes a golden when at most `maxDifferentPixels` pixels differ (32 by default), so anti-aliasing differences between developer machines and the CI runner don't fail goldens; `TolerantGoldenFileComparator.use()` enables it from a package's `test/flutter_test_config.dart`. `WidgetTester.loadSvgPictures()` loads the SVGs on screen, which would otherwise be missing from goldens. | — |

## Example apps

Separate workspace members, not shared packages. CI and melos treat them as
apps.

| App | Folder | Platforms | Purpose |
|-----|--------|-----------|---------|
| `solvo_ui_example` | `packages/solvo_ui/example` | Web | Showcase of the tokens and widgets, with one `*_showcase.dart` per component in `lib/src/widgets/`. Deployed to GitHub Pages. Its web icons and favicon are rendered from `packages/solvo_ui/assets/svg/logo.svg`. |
| `solvo_equations_painter_example` | `packages/solvo_equations_painter/example` | macOS, Web | Plots equations picked from `EquationPreset.all`, in `lib/src/models/`, because there is no expression parser. Styled with `solvo_ui`. Not deployed. |
