# Flutter widget and UI practices

- **Private widgets:** Break large `build()` methods into small private widget classes, composed together. Never create functions or methods that return a `Widget`.
- **Lists:** Use `ListView.builder` or `SliverList` for long lists (lazy loading).
- **Heavy work:** No network calls or heavy computation inside `build()`. The web has no isolates, so limit the size of a calculation instead of counting on `Isolate.run`.
- **Override order:** Put `@override` methods at the bottom of the class, after fields and private helpers.
- **UI components:** Use `solvo_ui` when it meets the need before building custom widgets.
- **Assets:** Never use hard-coded paths to assets.

## Folders and imports

Use a barrel file for each feature: a file with the same name as the folder that `export`s all the others in it, like `packages/solvo_ui/lib/src/tokens/tokens.dart`.

In `solvo_app`, the layers in `lib/` are `app` → `features` → `core`, and each imports only the ones after it. A feature never imports another feature: move what they share to `core/`. The files of a feature can import its barrel file. In `app/` and `core/`, a file imports the files of its own folder directly, and other folders through their barrel file. Blocs, events and states import the model files of `core/` directly, because the barrel files also export widgets.
