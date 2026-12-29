# Dependency graph

Derived from every `pubspec.yaml` in the workspace; only workspace-internal
edges are listed. Regenerate by reading the pubspecs — do not trust this file
after a large refactor.

## The rule

Dependencies flow strictly downward:

```
solvo_app                       ─> solvo_equations_painter, solvo_history_repository,
                                   solvo_solvers_repository, solvo_ui
solvo_ui_example                ─> solvo_ui
solvo_equations_painter_example ─> solvo_equations_painter, solvo_ui

solvo_app               ┄> solvo_test_utils   (dev only)
solvo_ui                ┄> solvo_test_utils   (dev only)
solvo_equations_painter ┄> solvo_test_utils   (dev only)
```

## App → packages

| App | Workspace dependencies |
|-----|------------------------|
| `solvo_app` | `solvo_equations_painter`, `solvo_history_repository`, `solvo_solvers_repository`, `solvo_ui`, `solvo_test_utils` (dev only) |

## Package → package

| Package | Workspace dependencies |
|---------|------------------------|
| `solvo_ui` | `solvo_test_utils` (dev only) |
| `solvo_equations_painter` | `solvo_test_utils` (dev only) |
| `solvo_history_repository` | *(none)* |
| `solvo_solvers_repository` | *(none)* |
| `solvo_test_optimizer` | *(none)* |
| `solvo_test_utils` | *(none — external `flutter_test` and `flutter_svg` only)* |

## Example apps

| Member | Workspace dependencies |
|--------|------------------------|
| `solvo_ui_example` | `solvo_ui` |
| `solvo_equations_painter_example` | `solvo_equations_painter`, `solvo_ui` |
