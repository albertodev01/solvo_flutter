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
| `melos run test-apps` | Tests `solvo_app` and `solvo_ui_example` (the showcase app) via `solvo_test_optimizer` |
| `melos run test-packages` | Tests the packages via the optimizer |
| `melos run upgrade-deps` | Bumps deps to the latest resolvable versions |

Both test scripts run `dart run solvo_test_optimizer:test --no-pub
--no-track-widget-creation`, which concatenates every `*_test.dart` under
`test/` into one generated entry point. Note that the scopes are **explicit
lists**, so a new package will silently go untested until it is added to the
relevant scope filter in the root `pubspec.yaml`.

For a single package or file, run from the package directory:

```bash
fvm flutter test --no-pub
fvm flutter test --no-pub test/path/file.dart
```

## CI

GitHub Actions, three workflows in `.github/workflows/`:

| Workflow | Trigger | What it covers |
|----------|---------|----------------|
| `solvo_apps_ci.yaml` | Pull requests | `solvo_app` |
| `solvo_packages_ci.yaml` | Pull requests | `solvo_equations_painter`, `solvo_test_optimizer`, `solvo_test_utils`, `solvo_ui`, `solvo_ui_example` |
| `flutter_web_showcase_deploy.yaml` | Push to `main` when `packages/solvo_ui/**` changes, or manual | Builds and deploys the showcase app to GitHub Pages |

Gates every member must pass:

```bash
dart format --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
```

Coverage is enforced with `coverde` at **100%** for all members. Generated
files (`*.g.dart`, `*.gr.dart`, `*.gen.dart`), l10n files, and `lib/gen/*` are
excluded from coverage.

## Adding a new package

1. Add it to `workspace:` in the root `pubspec.yaml`
2. Add it to the relevant melos test scope in the same file
3. `analysis_options.yaml` must contain only
   `include: ../../analysis_options.yaml`
4. Set `version: 1.0.0`
5. Write tests to 100% coverage
6. Add it to the matrix in `.github/workflows/solvo_packages_ci.yaml`
7. If it has golden tests, add `solvo_test_utils` under `dev_dependencies`
   and call `useTolerantGoldens()` from `test/flutter_test_config.dart`
