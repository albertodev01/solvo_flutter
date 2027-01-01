# State management (bloc) rules

1. **No global bloc** — Scope bloc to the smallest tree (page/view or section). Use `BlocProvider` at route level or section level.
2. **No bloc-to-bloc** — Do not call one bloc from another. A bloc constructor should never ask for another bloc. Share data via repositories.
3. **Repositories for shared data** — Fetch, cache, and share data in repositories; blocs use repositories.
4. **Routes create providers** — Instantiate repositories and blocs at route level.
5. **Views create, content uses builders** — The widget a route opens, `<Feature>View`, only creates the bloc with `BlocProvider`, above `<Feature>ViewWidget`. The content reacts to state with `BlocBuilder` or `BlocConsumer` and never creates the bloc. When only one state member is relevant for a rebuild, prefer `BlocSelector`. In a form, select a getter of the state without the results, such as `MatrixState.input`, and not a record: records compare the sets and maps inside them by identity, so an equal set still causes a rebuild. Keep the widgets that must not rebuild constant.
6. **Only the page or section entry widget knows bloc** — Child views/widgets receive data and callbacks as parameters (property drilling), not the bloc. They must not call `context.read`/`context.watch` on the feature bloc.
7. **Exception:** Sealed components (e.g. dialogs, bottom sheets) and sections may access bloc when tightly coupled to the view.
8. **One bloc per view or section** — Each view or section listens to a single bloc.
9. **No viewless bloc** — Every bloc is owned by a view or section.
10. **Formatting outside views** — `solvo_solvers_repository` formats numbers and expressions, next to the values they come from. Views show those texts and only add localized words. Any other formatting goes in the bloc state.
12. **State = ready-to-use** — State exposes plain parameters for the UI.
13. **Native in packages** — Platform code in separate packages.
14. **Avoid unnecessary interfaces** — Add interfaces only for testing or multiple implementations.
15. **Fakes vs mocks** — Prefer fakes when they simplify tests.
16. **Equatable + simple classes** — Use simple Dart classes with Equatable; do not use Freezed; use `json_serializable` with Equatable for JSON.
17. **Formatters/sanitizers/validation** — Define and reuse for fields centrally.

Bloc events should be modeled as **sealed classes** extending `Equatable`. The top-level sealed event class must not override `props`; each concrete event subclass overrides `props` with its own fields. The state class of a bloc must extend `Equatable` and define a `copyWith` method.
