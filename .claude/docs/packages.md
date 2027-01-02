# Packages

What the packages in `packages/` do, and what isn't obvious from their code. The
dependencies between them are in [CLAUDE.md](../CLAUDE.md).

The code of a package is in `lib/src/`, and only the libraries directly in
`lib/` are public. Outside the package, never import from `src/`: export what is
needed. The tests of a package can, and their folders don't have `src/`.

## `solvo_ui` — design system

The theme, the design tokens, the `BuildContext` theme extensions and the shared
widgets, all named `Solvo*`. The Nunito font is bundled in `assets/fonts/`, with
its license, which the pubspec adds to the licenses of the apps. The
`NotoSans-*.ttf` files next to it only contain the few characters that Nunito
doesn't have, listed in `SolvoTheme.fontFamilyFallback`. When the apps need a new
one, add it to the files, or the web downloads a font from Google to show it.
`SolvoIcons` renders the SVGs in `assets/svg/`: the logo, the tools and the
navigation.

## `solvo_equations_painter` — feature UI

`EquationsGraph` is an interactive Cartesian plane that plots functions, colors
the area between a curve and the x axis, marks points and draws dashed or solid
guides. It has pan, pinch and wheel zoom, detects discontinuities, and repaints
through a `ValueListenable` without rebuilding.

## `solvo_history_repository` — data

Keeps the 10 most recent calculations and saves them on the device, in the
`Storage` of `hydrated_bloc`. A `HistoryEntry` only has strings: the tool, the
input and the result as shown to the user, and the parameters to repeat the
calculation. The same input in the same tool replaces the old entry, and saved
entries that can't be read are skipped. When a save fails, the error goes to
`onSaveError` and the change stays in memory: the futures of `add` and `clear`
never fail because of the storage.

## `solvo_solvers_repository` — data

The calculations, on top of `equations`, with a folder for each tool. `common/`
reads and formats numbers and expressions, and has what the graphs need.

- No Flutter, `dart:ui` or localized strings: the app adds them with extensions.
- Results store the values, which aren't rounded, and calculate their texts from
  them: `discriminant` and `discriminantText`. In matrices, only the texts hide
  the rounding errors.
- A comma is a decimal separator, except in numbers such as `1,000`, which are
  errors in every language because they could also be a thousand:
  `String.hasAmbiguousComma` finds them.
- The names of the values of `IntegrationRule`, `RootMethod` and `SystemMethod`
  are in saved calculations and must not change.

## `solvo_test_optimizer` — tooling

Concatenates every `*_test.dart` under `test/` into one generated entry point, so
that CI finishes faster. The melos test scripts use it.

## `solvo_test_utils` — tooling

Test helpers, only for `dev_dependencies`. `TolerantGoldenFileComparator` passes
a golden when at most 32 pixels differ, because the CI runner anti-aliases
slightly differently from developer machines. `WidgetTester.loadSvgPictures()`
loads the SVGs on screen, which would otherwise be missing from goldens.

## Example apps

Separate workspace members, in the `example/` folder of their package. CI and
melos treat them as apps.

- **`solvo_ui_example`** (web) — showcase of the tokens and widgets, with one
  `*_showcase.dart` per component in `lib/src/widgets/`. Deployed to GitHub
  Pages, in `showcase/`. Its web icons and favicon are rendered from
  `packages/solvo_ui/assets/svg/logo.svg`.
- **`solvo_equations_painter_example`** (macOS, web) — plots up to 8 equations
  picked from `EquationPreset.all`, in `lib/src/models/`, because there is no
  expression parser. The graph always fills the window, and `EquationsPanel`
  opens over it in a bottom sheet. Styled with `solvo_ui`. Deployed to GitHub Pages,
  in `plot/`.
