# Dart practices

- **Comments:** Explain why, not what. No trailing comments.
- **Async:** Use `Future` for one-off work and `Stream` for sequences of events.
- **Errors:** Handle them explicitly, with the right exception types; never fail silently. Use custom exceptions for domain-specific failures.
- **Null safety:** Avoid `!` unless the value is guaranteed non-null. Prefer null-aware operators (`?.`, `??`) over pattern matching for simple null checks (e.g. `x?.isNotEmpty ?? false` instead of `if (x case final v? when v.isNotEmpty)`).
- **Patterns:** Use pattern matching and records where they genuinely reduce complexity (destructuring, multi-branch logic).
- **Collection transforms:** Build a collection derived from another with `Iterable` methods (`map`, `where`, `expand`), not a collection-`for` literal. Write `equations.map((equation) => equation.toGraphFunction()).toList()`, not `[for (final equation in equations) equation.toGraphFunction()]`. Finish with `.toList()` or `.toSet()` only when the receiver needs a `List` or `Set`. Keep a plain `for` loop when each step has side effects or depends on the previous one.
