# Flutter widget and UI practices

- **Composition:** Compose from smaller widgets; avoid deep nesting and extending widgets when composition suffices.
- **Private widgets:** Use small private `Widget` classes instead of private methods that return a `Widget`. Break large `build()` methods into reusable private widget classes. Never create functions that return `Widget`: create stateless widgets instead.
- **Lists:** Use `ListView.builder` or `SliverList` for long lists (lazy loading).
- **Heavy work:** Use `Isolate.run` for expensive work (e.g. JSON parsing) so the UI thread is not blocked. Do not do network calls or heavy computation inside `build()`.
- **Const:** Use `const` constructors in widgets and in `build()` wherever possible.
- **Override order:** Put `@override` methods at the bottom of the class, after fields and private helpers.
- **UI components:** Use `solvo_ui` when it meets the need before building custom widgets.
- **Assets:** Never use hard-coded paths to assets.

Use barrel files for features and take `packages/solvo_ui/lib/src/tokens` as an example. See that there is a `tokens.dart` file with the same name as the feature and it has a series of `export`s for all files in the same folder.

In `solvo_app`, the layers in `lib/` are `app` → `features` → `core`, and each imports only the ones after it. A feature never imports another feature: move what they share to `core/`. The files of a feature can import its barrel file. In `app/` and `core/`, a file imports the files of its own folder directly, and other folders through their barrel file. Blocs, events and states import the model files of `core/` directly, because the barrel files also export widgets.
