# CLAUDE.md

Guidance for Claude Code (claude.ai/code) when working in this repository.

## Overview

Flutter monorepo of **Solvo**, a numerical analysis project: **1 app**, **6
shared packages** and **2 example apps** (for `solvo_ui` and
`solvo_equations_painter`), managed with **Dart workspaces** and **Melos**,
hosted on GitHub.

## Where things are

`rules/` and this file are always in context. `docs/` and `examples/` are not:
open them when the task calls for it rather than guessing.

- [docs/apps.md](docs/apps.md) — how the app works, feature by feature
- [docs/packages.md](docs/packages.md) — what the packages and the example apps
  do, and what to be careful about
- [docs/workflows.md](docs/workflows.md) — melos scripts, CI gates, adding a
  package
- [examples/tests.md](examples/tests.md) — read it before writing a test file
- [examples/bloc.md](examples/bloc.md) — read it before writing bloc events or
  state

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
fvm flutter test integration_test -d macos  # from apps/solvo_app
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

- **`solvo_ui`** — design system: theme, tokens, shared widgets and icons.
- **`solvo_equations_painter`** — interactive graph of functions
  (`EquationsGraph`).
- **`solvo_history_repository`** — pure Dart: the most recent calculations.
- **`solvo_solvers_repository`** — pure Dart: reads what the user types,
  calculates and formats the results, without localized strings. It exports
  `Complex`, so the app doesn't depend on `equations`.
- **`solvo_test_optimizer`** — joins every test file into one, for a faster CI.
- **`solvo_test_utils`** — shared test helpers.

Routing uses `go_router`, state management `flutter_bloc`, and tests `mocktail`
and `bloc_test`.

## Lint rules

Strict analysis (`strict-casts`, `strict-inference`, `strict-raw-types`).
Notable rules: `prefer_single_quotes`, `require_trailing_commas`,
`prefer_const_constructors`, `public_member_api_docs`,
`lines_longer_than_80_chars`, `always_use_package_imports`, `avoid_print`.
Full config in the root `analysis_options.yaml`; the `analysis_options.yaml`
of each member only includes it, with a relative path
(`../../analysis_options.yaml`, or one level more for example apps).
