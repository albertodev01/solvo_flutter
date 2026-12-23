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

The Solvo application. Home and the navigation are in place; every tool still
shows `ComingSoonView`.

- **Startup** — `main.dart` calls `bootstrap()`, which opens the storage of
  the hydrated blocs and provides the `AppRouter` above `SolvoAppView`. When
  the storage can't be opened, for example because a second window of the
  desktop app is using it, `MemoryStorage` takes its place.
- **Folders** — one folder per feature in `lib/features/`, each with a barrel
  file. `app/` has the router, the shell and what the tools share.
- **Navigation** — `AppDestination` lists every page, and the router has one
  `StatefulShellRoute` branch for each value, in the same order. Branches stay
  alive, so a tool keeps its input while another one is open.
- **Layouts** — `WindowSize` picks the navigation: `AppBottomBar` below 600
  pixels, `AppNavigationRail` up to 1199 and `AppSidebar` from 1200. On
  phones the three solvers share one item and switch with `SolverHeader`.
- **Theme** — `AppThemeBloc`, a hydrated bloc created by `SolvoAppView`,
  follows the device until the user flips `ThemeModeToggle`. The toggle is at
  the bottom of `AppSidebar` and `AppNavigationRail`, and in `HomeHeader` on
  phones.
- **Languages** — English (the fallback) and Italian, following the device.
  Strings are in `lib/l10n/arb/`, sorted by key, and are read with
  `context.l10n`. Run `fvm flutter gen-l10n` in the app folder after changing
  them. A new language must also be added to `CFBundleLocalizations` in the
  `Info.plist` files of iOS and macOS.
- **Tests** — `test/utils/` has `TestMaterialApp` for a single widget and
  `pumpSolvoApp` for the whole application. Both keep the state of hydrated
  blocs in a `MemoryStorage`.
- Depends on `solvo_ui`. `firebase_core` is declared but not used yet.
- No flavors.
