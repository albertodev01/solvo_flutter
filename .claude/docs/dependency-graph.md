# Dependency graph

Derived from every `pubspec.yaml` in the workspace; only workspace-internal
edges are listed. Regenerate by reading the pubspecs — do not trust this file
after a large refactor.

## The rule

Dependencies flow strictly downward:

```
solvo_app        ─> (no workspace packages yet)
solvo_ui_example ─> solvo_ui

solvo_ui                ┄> solvo_test_utils   (dev only)
solvo_equations_painter ┄> solvo_test_utils   (dev only)
```

## App → packages

| App | Workspace dependencies |
|-----|------------------------|
| `solvo_app` | *(none — external `material_ui` and `firebase_core` only)* |

## Package → package

| Package | Workspace dependencies |
|---------|------------------------|
| `solvo_ui` | `solvo_test_utils` (dev only) |
| `solvo_equations_painter` | `solvo_test_utils` (dev only) |
| `solvo_test_optimizer` | *(none)* |
| `solvo_test_utils` | *(none — external `flutter_test` only)* |

## Example app

| Member | Workspace dependencies |
|--------|------------------------|
| `solvo_ui_example` | `solvo_ui` |
