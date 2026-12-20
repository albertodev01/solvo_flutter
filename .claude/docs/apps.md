# Apps

One Flutter application lives in `apps/`. Shared UI sits in `packages/` (see
[packages.md](packages.md)).

| App | Platforms | Purpose |
|-----|-----------|---------|
| `solvo_app` | Android, iOS, Web | The hyper-casual game |

## Entry point

| App | Entry point |
|-----|-------------|
| `solvo_app` | `main.dart` |

Run as:

```bash
fvm flutter run
```

## solvo_app

The game app. Currently a scaffold — single `main.dart` entry point with a
`MaterialApp`.

- Depends on `material_ui` (external) for the UI framework
- No flavors, no DI tree — grows as the project evolves
