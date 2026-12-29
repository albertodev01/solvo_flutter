# Workflows

Toolchain, melos scripts, CI gates, and deployment. Conventions for *writing*
code live in [../rules/](../rules/).

## Toolchain

Flutter is pinned in `.fvmrc` and every invocation goes through fvm:

```bash
fvm use                        # one-time: pin the Flutter version
dart pub global activate melos
melos bootstrap

fvm flutter run ...
fvm dart analyze
```

Dependency management is **Dart workspaces**: all members are listed under
`workspace:` in the root `pubspec.yaml`, and melos scripts live in the same
file under `melos:` (there is no separate `melos.yaml`).

## Melos scripts

| Script | What it does |
|--------|--------------|
| `melos run test-all` | `test-apps` then `test-packages` |
| `melos run test-apps` | Tests `solvo_app`, `solvo_ui_example` and `solvo_equations_painter_example` via `solvo_test_optimizer` |
| `melos run test-packages` | Tests the 6 packages via the optimizer |
| `melos run upgrade-deps` | Bumps deps to the latest resolvable versions |

Both test scripts run `dart run solvo_test_optimizer:test --no-pub
--no-track-widget-creation`, which concatenates every `*_test.dart` under
`test/` into one generated entry point. Note that the scopes are **explicit
lists**, so a new member must be added to the relevant scope filter in the root
`pubspec.yaml`: `tools/workspace_checks.dart` fails until it is.

For a single package or file, run from the package directory:

```bash
fvm flutter test --no-pub
fvm flutter test --no-pub test/path/file.dart
```

## CI

GitHub Actions, three workflows in `.github/workflows/`:

| Workflow | Trigger | What it covers |
|----------|---------|----------------|
| `solvo_apps_ci.yaml` | Pull requests | `solvo_app`, `solvo_equations_painter_example`, `solvo_ui_example` |
| `solvo_packages_ci.yaml` | Pull requests | `solvo_equations_painter`, `solvo_history_repository`, `solvo_solvers_repository`, `solvo_test_optimizer`, `solvo_test_utils`, `solvo_ui` |
| `flutter_web_showcase_deploy.yaml` | Push to `main` when `packages/solvo_ui/**` changes, or manual | Builds `solvo_ui_example` and pushes it to the `web_deployment` branch, for GitHub Pages |

Both pull request workflows run one job per member, then a single job
("Apps CI passed" and "Packages CI passed") that the branch ruleset can
require.

Before the gates of each member, both run the programs in `tools/` on the
whole repository, from its root:

| Program | What it checks |
|---------|----------------|
| `workspace_checks.dart` | The `workspace:` section, the READMEs, the CI matrices and the melos test scopes list every app and package |
| `arb_sorter.dart --check .` | The keys of the ARB files are sorted; without `--check`, it sorts them |
| `arb_validator.dart .` | Every language has the same messages as English, whose messages all have a description. The other languages don't need the `@` entries |

Run them with `fvm dart run tools/<program>`.

Gates every member must pass:

```bash
dart format --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
```

Coverage is enforced with `coverde` at **100%** for all members. CI filters
nothing out of the report, so generated files must opt out with
`// coverage:ignore-file`. The `l10n.yaml` of `solvo_app` already adds it to
the localization files.

## Adding a new package

1. Add it to `workspace:` in the root `pubspec.yaml`
2. Add it to the relevant melos test scope in the same file
3. Include the root lint rules from its `analysis_options.yaml` with
   `include: ../../analysis_options.yaml`
4. Set `version: 1.0.0`
5. Write tests to 100% coverage
6. Add it to the matrix in `.github/workflows/solvo_packages_ci.yaml`
7. If it has golden tests, add `solvo_test_utils` under `dev_dependencies`
   and call `TolerantGoldenFileComparator.use()` from
   `test/flutter_test_config.dart`
8. Add it to the table in `packages/README.md`, and to `CLAUDE.md`,
   [packages.md](packages.md) and [dependency-graph.md](dependency-graph.md)

A package that doesn't need Flutter, such as `solvo_history_repository`, has
`test` instead of `flutter_test` under `dev_dependencies`. The melos scripts
and CI treat it like the others.

An example app goes in the `example/` folder of its package and follows the
same steps, except that it belongs to the `test-apps` scope, to the matrix in
`.github/workflows/solvo_apps_ci.yaml`, and includes
`../../../analysis_options.yaml`.
