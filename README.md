<div align="center">
<img src="packages/solvo_ui/assets/svg/logo.svg" width="72px" height="72px" alt="Solvo logo" />
</div>
<div align="center">Flutter monorepo of Solvo - a numerical analysis project.</div>

---

# Overview

The content of this monorepo is split between the `apps/` folder, which contains all Flutter projects of the Solvo project, and the `packages/` folder, which contains a series of independent packages shared across the monorepo. We use the modular Dart [workspaces](https://dart.dev/tools/pub/workspaces) feature and the [melos](https://melos.invertase.dev/) tool to simplify CLI commands. The following diagram shows the main structure and core folders of the monorepo:

```
solvo_workspace
├── .claude/
├── apps/
│   ├── app_1/
│   ├── app_2/
│   └── ...
├── packages/
│   ├── package_1/
│   ├── package_2/
│   └── ...
├── tools/
├── analysis_options.yaml
├── LICENSE
├── pubspec.yaml
└── README.md
```

All applications and packages share the same `analysis_options.yaml` file at the root to ensure consistency across the monorepo. Packages in `packages/` never depend on the applications in `apps/`, and only share test helpers (`solvo_test_utils`) with each other. `solvo_ui` and `solvo_equations_painter` also have an example application in their `example/` folder. All CI-related configurations live in the root `.github/` folder.

> When a Pull Request that changes `packages/solvo_ui` or `packages/solvo_equations_painter` is merged into `main`, the web builds of their example applications are deployed to [GitHub Pages](https://albertodev01.github.io/solvo_flutter/), behind a landing page (`.github/pages/`). This is useful for checking our [design system](https://albertodev01.github.io/solvo_flutter/showcase/) and the [function plot](https://albertodev01.github.io/solvo_flutter/plot/) from a web browser, without having to download or install anything.

Please follow the default template when creating a new pull request, to ensure consistency and clarity.

## Setup fvm

We pin to a specific Flutter version to mitigate any issues that might arise from developers using different versions. The projects in this monorepo are meant to be used with the [`fvm`](https://fvm.app/) Flutter version manager. Make sure to follow the steps below to set it up correctly:

 1. After cloning the repo, install `fvm`. You can either install it globally or as a Dart dependency; either approach works the same way. Follow the installation guide in the official [documentation](https://fvm.app/documentation/getting-started/installation).
 2. Run `fvm use` to configure the Flutter version used by this project.
 3. Ready! Make sure to always use the `fvm` prefix in front of Dart and Flutter commands. For example, use `fvm flutter test` instead of `flutter test`, or `fvm dart analyze` instead of `dart analyze`.

Using `fvm` doesn't affect the Flutter or Dart version installed on your machine because everything is self-contained within the project folder and scoped to this repository.

> Note: If you decide not to use `fvm`, your local Flutter version must match the one defined in the `.fvmrc` file. This is to ensure that you're running the application on the **same** version as our CI and CD tools. We _strongly_ recommend using `fvm`.

If you are using VS Code (or any other fork such as Cursor), make sure that the `.vscode/settings.json` file has the Flutter SDK path pointing to the correct `fvm` version. If you are using Android Studio, go to "Settings -> Flutter -> Flutter SDK Path" and update the path to the `.fvm/flutter_sdk` directory from the project root.

## Setup melos

[Melos](https://melos.invertase.dev/) is a CLI tool that helps developers manage Dart and Flutter monorepo projects. It can run multiple tasks in a single command, such as running `build_runner` in parallel across different packages, which helps you save time. To install `melos`, run the following command:

```bash
dart pub global activate melos
```

After `melos` has been activated, run `melos bootstrap` and you're done. From now on, you can run a command from anywhere in the repository by calling `melos run <command-name>`. We have configured `melos` to work with `fvm`, so you need to complete the previous step before proceeding. For example:

 - `melos run test-all`: Runs `flutter test` in all Dart and Flutter projects of the workspace;
 - `melos run test-apps`: Runs `flutter test` in `solvo_app` and in the example applications of the packages;
 - `melos run test-packages`: Runs `flutter test` in all projects inside the `packages` folder, except for the example applications;
 - `melos run upgrade-deps`: Upgrades all dependencies to their latest resolvable versions.

All commands are defined in the top-level `pubspec.yaml` file (under the `melos` section), which you can use to add new commands or update existing ones.

## Solvo Application 

Solvo is an application that solves equations and systems, plots functions, analyses matrices and evaluates integrals. It runs on **Android**, **iOS**, **macOS**, **Windows** and the **web**.

<div align="center">
<picture>
<source media="(prefers-color-scheme: dark)" srcset=".github/images/integral_desktop_dark.png" />
<img src=".github/images/integral_desktop.png" width="800px" alt="The integral of x·sin(x) from 0 to π on a desktop, with the results of the four rules and the area on the graph" />
</picture>
</div>

See the [README of the application](apps/solvo_app/README.md) for its six tools and more screenshots. The [function plot](https://albertodev01.github.io/solvo_flutter/plot/) and the [design system](https://albertodev01.github.io/solvo_flutter/showcase/) also have a demo that runs in a web browser.

# License

The code is under the [MIT license](LICENSE). The Nunito font, in `packages/solvo_ui/assets/fonts/`, is under the [SIL Open Font License](packages/solvo_ui/assets/fonts/OFL.txt), like the characters of [Noto Sans](packages/solvo_ui/assets/fonts/OFL-NotoSans.txt) in the same folder.
