# Packages

3 workspace packages in `packages/`. For the full edge list see
[dependency-graph.md](dependency-graph.md).

Layers, from the bottom up:

- **design system** — theme, tokens, and shared widgets
- **feature UI** — self-contained widgets for a specific game mechanic
- **tooling** — developer and CI tooling

## Design system

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_ui` | design system | Theme (`SolvoTheme`), design tokens (colors, spacing, radii, durations), extensions, and shared widgets (`SolvoButton`, `SolvoToggle`, `SolvoFeedback`, `SolvoLoadingIndicator`). Has a showcase example app under `example/`, deployed to GitHub Pages. | — |

## Feature UI

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_equations_painter` | feature UI | Interactive Cartesian plane that plots functions (`EquationsGraph`, `GraphFunction`, `EquationsGraphController`, `EquationsGraphStyle`). Pan, pinch and wheel zoom; detects discontinuities; repaints through a `ValueListenable` without rebuilding. Goldens live in `test/golden/` and their test file stays at the root of `test/` so paths resolve under `solvo_test_optimizer`. | — |

## Tooling

| Package | Layer | Purpose | Workspace deps |
|---------|-------|---------|----------------|
| `solvo_test_optimizer` | tooling | Concatenates every `*_test.dart` under `test/` into one generated entry point so CI runners finish faster. This is what `melos run test-*` invokes. | — |

## Notes

- `packages/solvo_ui/example` is a separate workspace member (showcase
  app), not a shared package.
