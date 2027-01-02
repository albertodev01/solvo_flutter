# Workflows

Melos scripts, CI gates and deployment. The basic commands are in
[CLAUDE.md](../CLAUDE.md).

## Melos scripts

| Script | What it does |
|--------|--------------|
| `melos run test-all` | `test-apps` then `test-packages` |
| `melos run test-apps` | Tests the app and the example apps |
| `melos run test-packages` | Tests the packages |
| `melos run workspace-checks` | Runs the programs in `tools/`, listed below, then checks their format, analyzes and tests them |
| `melos run upgrade-deps` | Bumps deps to the latest resolvable versions |

The test scripts run `dart run solvo_test_optimizer:test --no-pub
--no-track-widget-creation`. Their scopes are **explicit lists**, so a new member
must be added to the relevant one: `tools/workspace_checks.dart` fails until it
is.

## CI

GitHub Actions, five workflows in `.github/workflows/`:

| Workflow | Trigger | What it covers |
|----------|---------|----------------|
| `solvo_ci.yaml` | Pull requests | Calls the next two, then builds the app and runs its integration tests |
| `solvo_apps_ci.yaml` | Called by `solvo_ci.yaml` | The app and the example apps |
| `solvo_packages_ci.yaml` | Called by `solvo_ci.yaml` | The packages |
| `flutter_web_showcase_deploy.yaml` | Push to `main` when `solvo_ui`, `solvo_equations_painter` or `.github/pages/` change, or manual | Builds the two example apps and deploys them to GitHub Pages, in `showcase/` and `plot/`, with the landing page of `.github/pages/` |
| `solvo_app_web_deploy.yaml` | Push to `main`, or manual from `main` | Builds the app for the web and deploys it to Firebase Hosting, at <https://solvo-app-219ce.web.app> |

The apps and packages workflows run one job per member. They have
`fail-fast: true`: the first failure cancels the other jobs of the same
workflow, but not those of the other one. `solvo_ci.yaml` turns their results
into a single job each, "Apps CI passed" and "Packages CI passed": the branch
ruleset requires them by name, so don't rename them.

When both pass, "Build solvo_app" builds the app in release mode for the web and
macOS, without starting it. At the same time, "Integration tests" runs
`flutter test integration_test -d macos` on the app. A new push to a pull
request cancels the previous run.

Every job that runs code has `timeout-minutes`, because the default of GitHub is
6 hours and an endless loop in a test would use all of them.

The workflows can only read the repository: a new one needs its own
`permissions`. Only the `deploy` job of the showcase can publish to GitHub
Pages. It is separate from the build, and must not run any code of the
repository or of its dependencies. The landing page takes its logo, icons and
fonts from the build of the showcase. The web builds use `--no-web-resources-cdn`,
which serves the engine with the app instead of loading it from Google. The source of GitHub Pages, in the settings
of the repository, must be "GitHub Actions".

The app is deployed in the same way: only the `deploy` job of
`solvo_app_web_deploy.yaml` uses the key of Firebase. It needs two secrets of
the repository:

- `FIREBASE_SERVICE_ACCOUNT_SOLVO_APP_219CE`, the key that can publish, created
  by `firebase init hosting:github`.
- `FIREBASE_JSON`, the content of `apps/solvo_app/firebase.json`, which Git
  ignores. After changing that file, update the secret from the root with
  `gh secret set FIREBASE_JSON < apps/solvo_app/firebase.json`.

The workflows install Flutter with `.github/actions/setup-flutter`, and packages with
`flutter pub get --enforce-lockfile`, which fails when `pubspec.lock` isn't up to
date. Every external action is pinned to a commit, with the version in a
comment, because a tag can be moved to other code. Dependabot
(`.github/dependabot.yml`) opens a pull request each month to update the actions,
and another for the Dart packages.

Before the gates of each member, the apps and packages workflows run the
programs in `tools/` on the whole repository, from its root:

| Program | What it checks |
|---------|----------------|
| `workspace_checks.dart` | The `workspace:` section, the READMEs, the CI matrices and the melos test scopes list every app and package |
| `arb_sorter.dart --check .` | The keys of the ARB files are sorted; without `--check`, it sorts them |
| `arb_validator.dart .` | Every language has the same messages as English, whose messages all have a description. The other languages don't need the `@` entries |

Run them with `fvm dart run tools/<program>`. The `tools/` folder isn't a member
of the workspace, so the same workflows also run `dart format`, `dart analyze`
and `dart test` on it, right after these programs.

Every program has its tests in `tools/test/`. They run it as a separate process
in a `Sandbox`, a temporary folder, and check its exit code and what it prints.
Run them from the root with `fvm dart test tools`.

Gates every member must pass:

```bash
dart format --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
```

Coverage is enforced at **100%** for all members by `tools/coverage_check.dart`,
which reads the report of the tests and lists the lines that aren't covered. To
run it from the root, after the tests of a member with `--coverage`:

```bash
fvm dart run tools/coverage_check.dart apps/solvo_app/coverage/lcov.info
```

Nothing is filtered out of the report, so generated files must opt out with
`// coverage:ignore-file`. The `l10n.yaml` of
`solvo_app` already adds it to the localization files.

## Adding a new package

1. Add it to `workspace:` in the root `pubspec.yaml`
2. Add it to the relevant melos test scope in the same file
3. Include the root lint rules from its `analysis_options.yaml` with
   `include: ../../analysis_options.yaml`
4. Set `version: 1.0.0`
5. Put the code in `lib/src/` and export the public part from
   `lib/<package>.dart`
6. Write tests to 100% coverage
7. Add it to the matrix in `.github/workflows/solvo_packages_ci.yaml`
8. If it has goldens, follow [writing-tests.md](../rules/writing-tests.md)
9. Add it to the table in `packages/README.md`, and to `CLAUDE.md` and
   [packages.md](packages.md)

A package that doesn't need Flutter, such as `solvo_history_repository`, has
`test` instead of `flutter_test` under `dev_dependencies`. The melos scripts
and CI treat it like the others.

An example app goes in the `example/` folder of its package and follows the
same steps, except that it belongs to the `test-apps` scope, to the matrix in
`.github/workflows/solvo_apps_ci.yaml`, and includes
`../../../analysis_options.yaml`.
