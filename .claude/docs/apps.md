# Apps

One Flutter application lives in `apps/`. Shared UI sits in `packages/` (see
[packages.md](packages.md)).

| App | Platforms | Purpose |
|-----|-----------|---------|
| `solvo_app` | Android, iOS, macOS, Windows, Web | The Solvo application, published to the stores |

## Entry point

| App | Entry point |
|-----|-------------|
| `solvo_app` | `lib/main.dart` |

Run as:

```bash
fvm flutter run
```

## solvo_app

The Solvo application. Currently a placeholder — a single `main.dart` entry
point with a `MaterialApp`, excluded from coverage with `coverage:ignore`.

- Depends on `material_ui` (external) for the UI framework and
  `firebase_core` (external)
- Does not depend on any workspace package yet
- No flavors, no DI tree — grows as the project evolves
