# Flutter style and code quality

- **SOLID:** Apply SOLID principles. Prefer composition over inheritance; keep UI logic separate from business logic.
- **Naming:** Meaningful, consistent names; avoid abbreviations. `PascalCase` for classes, `camelCase` for members/variables/functions/enums, `snake_case` for files.
- **Line length:** Max 80 characters; wrap docs and code to stay within the limit.
- **Formatting:** Use `dart format`, add a blank line before and after constructors or grouped variable blocks. Move constructors before parameter declarations.
- **Control flow:** Always place the body of control-flow statements (`if`, `for`, `while`, etc.) on a separate line with curly braces — even for single statements. The `always_put_control_body_on_new_line` and `curly_braces_in_flow_control_structures` lints enforce this.
- **Functions:** Short, single-purpose (aim for around 20-25 lines). Use arrow syntax for one-line functions.
- **Immutability:** Prefer immutable data; widgets (especially `StatelessWidget`) must be immutable.
- **Errors:** Handle errors explicitly; do not fail silently.
- **Widgets:** Use standalone widget classes and avoid functions that return widgets.

Style and lint are enforced by the root `analysis_options.yaml`.