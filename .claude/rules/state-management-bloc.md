# State management (bloc) rules

- **One bloc per view or section** — Each bloc is owned by a view or section, which listens only to that bloc. Scope it to the smallest tree: no global blocs.
- **No bloc-to-bloc** — A bloc never calls another one or asks for it in its constructor. Repositories fetch, cache and share data, and blocs use them.
- **Views create, content uses** — The widget a route opens, `<Feature>View`, only creates the bloc with `BlocProvider`, above `<Feature>ViewWidget`. The content reacts to the state and never creates the bloc. Shared repositories are created once, in `bootstrap()`.
- **Only the page or section entry widget knows the bloc** — Child widgets receive data and callbacks as parameters, and must not call `context.read`/`context.watch` on the feature bloc. Exception: sealed components (e.g. dialogs, bottom sheets) and sections tightly coupled to the view.
- **State is ready to use** — It exposes plain parameters for the UI. `solvo_solvers_repository` formats numbers and expressions, next to the values they come from: views show those texts and only add localized words. Any other formatting goes in the bloc state.
- **Prefer `BlocSelector`** — Avoid a `BlocBuilder` above the whole page: every event would rebuild all of it. Keep the layout outside, and give each section that changes its own `BlocSelector`, with only what it shows. Use `BlocBuilder` only for a section that needs (almost) the whole state.
  - Make the sections `const`, or create them above the selector: Flutter only skips a widget when it gets the same instance.
  - For a form, select a getter of the state without the results, such as `MatrixState.input`. Don't select a record or a collection that is created again with equal content: sets, maps and lists are compared by identity, also inside records, so it would still rebuild.
  - Test it by checking that the widget is the `same` instance after an event that must not rebuild it.
- **Equatable, not Freezed** — Events are **sealed classes** that extend `Equatable`: the top-level one must not override `props`, and each concrete event does, with its own fields. The state extends `Equatable` and has a `copyWith` method.
- **Validation** — Define the formatters, sanitizers and validation of fields centrally, and reuse them.
- **Interfaces** — Add them only for testing or multiple implementations. Platform code goes in separate packages.
