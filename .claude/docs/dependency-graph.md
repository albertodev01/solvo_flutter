# Dependency graph

Derived from every `pubspec.yaml` in the workspace; only workspace-internal
edges are listed. Regenerate by reading the pubspecs — do not trust this file
after a large refactor.

## The rule

Dependencies flow strictly downward:

```
solvo_app        ─> (no workspace packages yet)
solvo_ui_example ─> solvo_ui
```

## App → packages

| App | Workspace dependencies |
|-----|------------------------|
| `solvo_app` | *(none — external `material_ui` and `firebase_core` only)* |

## Package → package

| Package | Workspace dependencies |
|---------|------------------------|
| `solvo_ui` | *(none — external `material_ui`, `flutter_svg` and `equatable` only)* |
| `solvo_equations_painter` | *(none — external `material_ui` and `equatable` only)* |
| `solvo_test_optimizer` | *(none)* |

## Example app

| Member | Workspace dependencies |
|--------|------------------------|
| `solvo_ui_example` | `solvo_ui` |
