# Packages

3 workspace packages in `packages/`. For the full edge list see
[dependency-graph.md](dependency-graph.md).

Layers, from the bottom up:

- **design system** — theme, tokens, and shared widgets
- **feature UI** — self-contained widgets for a specific feature, such as
  plotting functions
- **tooling** — developer and CI tooling

## Design system

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_ui` | design system | Theme (`SolvoTheme`, `SolvoColors`, Nunito font bundled in `assets/fonts/`), design tokens (`SolvoPalette`, `SolvoSpacing`, `SolvoRadius`, `SolvoBorderRadius`, `SolvoDurations`, `SolvoCurves`), `BuildContext` theme extensions, shared widgets (`SolvoButton`, `SolvoToggle`, `SolvoFeedback`, `SolvoLoadingIndicator`), and `SolvoIcons`, which renders `assets/logo.svg` through `flutter_svg`. Has a showcase example app under `example/`, deployed to GitHub Pages. | — |

## Feature UI

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_equations_painter` | feature UI | Interactive Cartesian plane that plots functions (`EquationsGraph`, `EquationsGraphControls`, `EquationsGraphController`, `GraphFunction`, `GraphViewport`, `FunctionSampler`, `EquationsGraphStyle`). Pan, pinch and wheel zoom; detects discontinuities; repaints through a `ValueListenable` without rebuilding. Goldens live in `test/golden/` and their test file stays at the root of `test/` so paths resolve under `solvo_test_optimizer`. | — |

## Tooling

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_test_optimizer` | tooling | Concatenates every `*_test.dart` under `test/` into one generated entry point so CI runners finish faster. This is what `melos run test-*` invokes. | — |

## Notes

- `packages/solvo_ui/example` (`solvo_ui_example`) is a separate workspace
  member (showcase app), not a shared package. Its web icons and favicon are
  rendered from `packages/solvo_ui/assets/logo.svg`.
