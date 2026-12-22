# Packages

4 workspace packages in `packages/`. For the full edge list see
[dependency-graph.md](dependency-graph.md).

Layers, from the bottom up:

- **design system** — theme, tokens, and shared widgets
- **feature UI** — self-contained widgets for a specific feature, such as
  plotting functions
- **tooling** — developer and CI tooling

## Design system

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_ui` | design system | Theme (`SolvoTheme`, `SolvoColors`, Nunito font bundled in `assets/fonts/`), design tokens (`SolvoPalette`, `SolvoSpacing`, `SolvoRadius`, `SolvoBorderRadius`, `SolvoDurations`, `SolvoCurves`), `BuildContext` theme extensions, shared widgets (`SolvoButton`, `SolvoChip`, `SolvoFeedback`, `SolvoLoadingIndicator`, `SolvoSectionCard`, `SolvoSegmentedControl`, `SolvoTextField`, `SolvoToggle`, `SolvoValueTile`), and `SolvoIcons`, which renders the SVGs in `assets/svg/` (logo, tool and navigation icons) through `flutter_svg`. Has a showcase example app under `example/`, deployed to GitHub Pages. Goldens use the tolerant comparator from `solvo_test_utils`. | `solvo_test_utils` (dev) |

## Feature UI

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_equations_painter` | feature UI | Interactive Cartesian plane that plots functions (`EquationsGraph`, `EquationsGraphControls`, `EquationsGraphController`, `GraphFunction`, `GraphViewport`, `FunctionSampler`, `EquationsGraphStyle`). Pan, pinch and wheel zoom; detects discontinuities; repaints through a `ValueListenable` without rebuilding. Goldens live in `test/golden/` and their test file stays at the root of `test/` so paths resolve under `solvo_test_optimizer`. Goldens use the tolerant comparator from `solvo_test_utils`. | `solvo_test_utils` (dev) |

## Tooling

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_test_optimizer` | tooling | Concatenates every `*_test.dart` under `test/` into one generated entry point so CI runners finish faster. This is what `melos run test-*` invokes. | — |
| `solvo_test_utils` | tooling | Shared test helpers, added only under `dev_dependencies`. `TolerantGoldenFileComparator` passes a golden when at most `maxDifferentPixels` pixels differ (32 by default), so anti-aliasing differences between developer machines and the CI runner don't fail goldens; `useTolerantGoldens()` enables it from a package's `test/flutter_test_config.dart`. | — |

## Notes

- `packages/solvo_ui/example` (`solvo_ui_example`) is a separate workspace
  member (showcase app), not a shared package. Its web icons and favicon are
  rendered from `packages/solvo_ui/assets/svg/logo.svg`.
