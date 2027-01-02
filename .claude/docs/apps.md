# solvo_app

The only application in `apps/`, for Android, iOS, macOS, Windows and the web. It
has no flavors, and starts from `lib/main.dart`.

- **Startup** — `main.dart` calls `bootstrap()`, which opens the storage of
  the hydrated blocs and provides the `AppRouter` and the `HistoryRepository`,
  which uses the same storage, above `SolvoAppView`. When the storage can't be
  opened, for example because a second window of the desktop app is using it,
  `MemoryStorage` takes its place.
- **Folders** — three layers in `lib/`: `app/` has the router and the shell,
  `features/` the home page and the tools, and `core/` what they share. What
  each can import is in [flutter-widgets.md](../rules/flutter-widgets.md).
  - Each feature has a barrel file and, as needed, the `bloc/`, `extensions/`,
    `model/`, `view/` and `widget/` subfolders.
  - `core/` has one barrel file for each folder, but none for the whole of it,
    on purpose.
- **Solvers** — they are all in `solvo_solvers_repository`, which has no
  localized strings and no Flutter types. The app adds what it needs with
  extensions, such as `IntegrationRuleExtension.label`,
  `SystemFailureExtension.message` and `PlaneBoundsExtension.toRect`. It
  imports `Complex` from there, and never `equations`.
- **Pages** — `<Feature>View` reads the repositories of its bloc from the
  context. `<Feature>ViewWidget` is only public for the tests.
- **Navigation** — `AppDestination` lists every page, and the router has one
  `StatefulShellRoute` branch for each value, in the same order. Branches stay
  alive, so a tool keeps its input while another one is open.
- **Layouts** — `WindowSize` picks the navigation: `AppBottomBar` below 600
  pixels, `AppNavigationRail` up to 1199 and `AppSidebar` from 1200. On
  phones the three solvers share one item and switch with `SolverHeader`.
  `PageScrollView`, in `HomeView` and `ToolPage`, centers the content and
  scrolls only when it doesn't fit; tool pages start from the top on phones.
  `ToolPage.sections`, in `MatrixView` and `NonlinearView`, uses
  `LazyPageScrollView` on phones: it builds the form and the cards near the
  screen, and the other cards when the user scrolls to them. Cards far from the
  screen lose their state, except for `FittedGraph`, which keeps the view of the
  user.
  `LimitedWidth` stops the content of every page at the same width, except for
  the function plot, which fills the window.
- **Theme** — `AppThemeBloc`, a hydrated bloc created by `SolvoAppView`,
  follows the device until the user flips `ThemeModeToggle`. The toggle is at
  the bottom of `AppSidebar` and `AppNavigationRail`, and in `HomeView` on
  phones.
- **Home** — the tools, then the 10 most recent calculations in `HistoryList`,
  numbered from the newest, with `ClearHistoryButton`, which asks for
  confirmation. A mouse highlights the row below it, but only the button of
  the row opens the calculation.
  The list doesn't change while the page is hidden, because it would slow down
  the frame that shows the results of a tool.
- **History** — `IntegralBloc`, `MatrixBloc`, `NonlinearBloc`,
  `PolynomialBloc` and `SystemBloc` add a `HistoryEntry` to the
  `HistoryRepository` after each successful calculation that the user submits,
  except for integrals that may be wrong. Opening a link or a past calculation
  shows its results without changing the history.
  `HistoryBloc`, on the home page, follows the repository and turns the name
  of the tool into an `AppDestination`, skipping unknown tools: renaming a
  value of `AppDestination` hides its saved entries. The texts must not have
  translated words, because the language can change. The function plot saves
  nothing: it has no submit step.
- **Links** — the button of each past calculation opens its tool with the
  `parameters` of the entry in the link, such as `/integrals?f=x&a=0&b=1`.
  `toParameters` and `tryFromParameters`, in `IntegralState`, `MatrixState`,
  `NonlinearState`, `PolynomialState` and `SystemState`, write and read them:
  saved entries depend on their names. A bloc with an initial state calculates it in its
  constructor, not in an event: otherwise the page blinks, because it appears
  without results for one frame. The router gives the page another key each
  time an entry is opened, because the text fields only read their initial
  text.
- **Shared widgets** — `FittedGraph` is a framed graph that moves to the given
  bounds, with one scale for both axes or with `hasSameScales: false` one for
  each, and `ResultTable` a table whose rows can scroll below the header.
  `ScrollPanel` is content that scrolls inside a card.
  `EmptyResult` takes the place of a result before the first calculation.
  `WideGraphBox` makes the graphs below the results half as tall as wide.
  `SectionPair` puts two cards side by side, or in a column when narrow.
  `ResultTile` and `PropertyTile` are the rows of a result. `MatrixGrid`,
  `MatrixCell`, `MatrixEntryBar` and `MatrixFactors` type and draw matrices,
  also augmented ones, with a line before the last column.
- **Input errors** — `inputErrorOf` and `inputMessageOf`, in `core/input/`,
  explain numbers such as `1,000`, and otherwise use the error of the field.
- **Polynomial equations** — `PolynomialBloc` keeps the text of each
  coefficient by its power, also of those above the current degree, and removes
  the solution on every change. "Any" changes the degree one at a time, from 1
  to 8, and is separate from the degree: a cubic can be in either mode. With
  extreme coefficients the `equations` package returns wrong roots without an
  error, so `PolynomialSolver` checks every root; it also joins the slightly
  different values of a repeated root. The roots and the properties scroll
  inside `PolynomialResult`, which is as tall as the form, except on phones.
  With complex coefficients, a message replaces the graph.
- **Nonlinear equations** — `NonlinearBloc` keeps the texts and the method, and
  removes the solution on every change. The `equations` package tells when a
  method runs out of steps, but not when it converges to an asymptote or a
  jump: `NonlinearSolver` looks at the function nearby to notice it.
  `RootFailure` has the reasons shown to the user. The guesses scroll inside
  the results card, which is as tall as the form, except on phones, where they
  are all below the graph. `NonlinearGraph` links the guesses with dashed
  lines.
- **Function plot** — `PlotBloc` keeps the functions and the traced point.
  There are at most `PlotFunction.maxCount` functions, one for each color of
  `PlotGraph.colorOf`.
  `ExpressionEvaluator.tryParse`, in `solvo_solvers_repository`, reads what
  people type, which `String.toExpression` first rewrites in the syntax of the
  `equations` package. Tapping the graph traces the closest curve. The
  functions are in `FunctionsCard` beside the graph. On phones and tablets,
  `FunctionsButton` opens them in `FunctionsPanel`, which can't be dragged
  because the same gesture scrolls the functions. Those left empty are removed
  when it closes. The visible part of the plane is not in the bloc:
  `PlotGraph` owns it.
- **Integrals** — `IntegralBloc` keeps the texts, the rule and the number of
  intervals. `IntegralSolver`, in `solvo_solvers_repository`, calculates every
  rule at once, so choosing another one only changes what is highlighted.
  Editing a text or moving the slider removes the solution, and only the button
  (or submitting a field) calculates a new one. The adaptive rule has a limit
  on how many times it evaluates the function, because those that oscillate too
  much would freeze the application. The solver trusts it only when it is close
  to an estimate from samples of the function, and trusts the others only when
  they are close to it: `isReliableFor` tells which ones. The page warns when
  the selected rule isn't reliable, and the history skips it. Desktops have `RuleSelector` and `RuleTable`,
  smaller windows have `RuleList`. `IntegralGraph` moves the view to the area
  of each new integral.
- **Matrices** — `MatrixBloc` keeps the text of each cell, also of those hidden
  by a smaller size, and removes the analysis on every change.
  `MatrixAnalyzer` calculates everything at once and formats it. It uses
  `ComplexMatrix` also for real values, except for the eigenvectors, and hides
  rounding errors. The `equations` package doesn't check that a matrix is
  Hermitian before the Cholesky decomposition, so the analyzer does. Cells are
  text fields, except on phones, where they open `MatrixEntryBar` above the
  keyboard. `MatrixFactors` draws the transpose, the inverse and the factors.
- **Linear systems** — `SystemBloc` keeps the text of each cell, with the known
  values always in column `SystemState.knownColumn`, so they stay in place when
  the size changes. `LinearSystemSolver` calculates the direct methods from the
  decompositions of `ComplexMatrix`, because the page shows the factors, and
  gets every step of the iterative ones from the `equations` package. Both use
  complex numbers also for real values. It compares the rank of the
  coefficients with the one of the augmented matrix to tell no solution from
  infinitely many. `SystemFailureReason` has the reasons shown to the user in
  `SystemMethodForm`, whose settings scroll above the button. `SystemWorkCard`
  shows the matrices or the steps. `SystemGraph` is there with two unknowns and
  real values; its vertical lines are solid guides, because they aren't
  functions of x.
- **Languages** — English (the fallback) and Italian, following the device.
  Strings are in `lib/l10n/arb/`, sorted by key, and are read with
  `context.l10n`. Run `fvm flutter gen-l10n` in the app folder after changing
  them. A new language must also be added to `CFBundleLocalizations` in the
  `Info.plist` files of iOS and macOS.
- **Tests** — `test/utils/` has `TestMaterialApp` for a single widget and
  `pumpSolvoApp` for the whole application. Both keep the state of hydrated
  blocs and the history in a `MemoryStorage`. `createHistory`,
  `solveIntegral`, `solveEquation`, `solvePolynomial`, `solveSystem` and
  `analyzeMatrix` create the data to show.
- **Goldens** — `test/solvo_app_golden_test.dart` compares every page, with a
  result on screen, at the three window sizes, plus a few in dark mode and with
  large text. It opens the tools from links with their parameters.
- **Integration tests** — `integration_test/app_test.dart` runs the real
  application on macOS, with the plugins, files and fonts that the other tests
  replace: `fvm flutter test integration_test -d macos`. Keep every test in that
  file, because each file is another build, and only add what a widget test
  can't check. They save in a temporary folder, except for the one that calls
  `main()`: it opens the real data of the device, so it must not calculate
  anything. `solvo_test_optimizer` and the coverage don't include them.
