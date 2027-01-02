# Flutter style

`analysis_options.yaml` and `dart format` enforce most of the style. This is
what they don't check:

- **Structure:** Prefer composition over inheritance; keep UI logic separate from business logic.
- **Naming:** Meaningful, consistent names, without abbreviations.
- **Formatting:** Add a blank line before and after constructors or grouped variable blocks.
- **Functions:** Short, single-purpose (aim for around 20-25 lines). Use arrow syntax for one-line functions.
