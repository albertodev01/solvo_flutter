# CLAUDE.md

Guidance for Claude Code (claude.ai/code) when working in this repository.

## Overview

Flutter monorepo of **Solvo**, a numerical analysis project: **1 app**, **6
shared packages** and **2 example apps** (for `solvo_ui` and
`solvo_equations_painter`), managed with **Dart workspaces** and **Melos**,
hosted on GitHub.

## Where things are

```
.claude/
  CLAUDE.md    this file — always in context
  rules/       coding conventions — always in context
  examples/    canonical code to copy — read on demand
  docs/        map of the repo — read on demand
```

`rules/` and this file are always loaded; `examples/` and `docs/` are not, so
open them when the task calls for it rather than guessing.

**Map of the repo** — generated from the pubspecs and project sources:

- [docs/apps.md](docs/apps.md) — the app: purpose, platforms, entry point
- [docs/packages.md](docs/packages.md) — all 6 packages and the 2 example
  apps: one-line purpose, layer, workspace dependencies
- [docs/dependency-graph.md](docs/dependency-graph.md) — actual dependency
  edges
- [docs/workflows.md](docs/workflows.md) — melos scripts, CI gates,
  coverage thresholds, adding a package

**Conventions** — [rules/](rules/): `dart-practices.md`, `documentation.md`,
`flutter-style.md`, `flutter-widgets.md`, `state-management-bloc.md`,
`writing-tests.md`.

**Code to copy** — [examples/tests.md](examples/tests.md) before writing a
test file, [examples/bloc.md](examples/bloc.md) before writing bloc events or
state.

## Quick commands

```bash
# Setup (one-time)
fvm use && dart pub global activate melos && melos bootstrap

# Always prefix flutter/dart with fvm
fvm flutter run
fvm dart analyze
fvm dart format .

# Tests
melos run test-all                    # app + packages
fvm flutter test --no-pub             # single package, from its directory
fvm flutter test --no-pub test/path/file.dart
```

Flutter version is pinned in `.fvmrc`. Melos scripts and the workspace member
list both live in the root `pubspec.yaml`.

## Architecture

Dependencies flow strictly downward:

```
solvo_app                       → solvo_ui, solvo_equations_painter,
                                  solvo_history_repository,
                                  solvo_solvers_repository, material_ui,
                                  flutter_bloc, hydrated_bloc,
                                  path_provider, equatable,
                                  go_router (external)
solvo_ui_example                → solvo_ui, material_ui (external)
solvo_equations_painter_example → solvo_equations_painter, solvo_ui,
                                  material_ui (external)
solvo_ui                        → material_ui, flutter_svg, equatable
                                  (external)
solvo_equations_painter         → material_ui, equatable (external)
solvo_history_repository        → hydrated_bloc, equatable (external)
solvo_solvers_repository        → equations, equatable (external)
solvo_test_utils                → flutter_test, flutter_svg (external)
```

`solvo_app`, `solvo_ui` and `solvo_equations_painter` use `solvo_test_utils` as
a `dev_dependency` only.

- **`solvo_ui`** — design system: theme (Nunito font), tokens (colors,
  spacing, radii, durations), shared widgets, and the logo and tool SVGs
  exposed through `SolvoIcons`. Has a showcase example app under `example/`,
  deployed to GitHub Pages.
- **`solvo_equations_painter`** — interactive Cartesian plane that plots
  functions, colors the area below them, marks points and draws guides
  (`EquationsGraph`).
  Has an example app under `example/`, styled with `solvo_ui`. Goldens must
  stay in a test file at the root of `test/` so their paths resolve under
  `solvo_test_optimizer`.
- **`solvo_history_repository`** — pure Dart: keeps the 10 most recent
  calculations and saves them in the `Storage` of `hydrated_bloc`
  (`HistoryRepository`, `HistoryEntry`).
- **`solvo_solvers_repository`** — pure Dart: reads what the user types,
  calculates and formats the results. They store the values, and their texts
  are getters with `Text` at the end. It has no localized strings: the app adds
  them with extensions. It exports `Complex`, so the app doesn't depend on
  `equations`.
- **`solvo_test_optimizer`** — concatenates every `*_test.dart` under
  `test/` into one generated entry point so CI finishes faster.
- **`solvo_test_utils`** — shared test helpers, used only as a
  `dev_dependency`. Its `TolerantGoldenFileComparator` lets goldens pass when
  at most 32 pixels differ, because the CI runner anti-aliases slightly
  differently from developer machines. A package with goldens enables it with
  `TolerantGoldenFileComparator.use()` in `test/flutter_test_config.dart`.
  Goldens with SVGs call `tester.loadSvgPictures()` first.

## Key patterns

Conventions are in [rules/](rules/) and are not repeated here. What the rules
don't cover:

- **Routing** — `go_router`.
- **Test tooling** — `mocktail`, `bloc_test`.
- **State management** — `flutter_bloc`, with the scoping and modelling rules
  in `rules/state-management-bloc.md`.

## Lint rules

Strict analysis (`strict-casts`, `strict-inference`, `strict-raw-types`).
Notable rules: `prefer_single_quotes`, `require_trailing_commas`,
`prefer_const_constructors`, `public_member_api_docs`,
`lines_longer_than_80_chars`, `always_use_package_imports`, `avoid_print`.
Full config in the root `analysis_options.yaml`; the `analysis_options.yaml`
of each member only includes it, with a relative path
(`../../analysis_options.yaml`, or one level more for example apps).
