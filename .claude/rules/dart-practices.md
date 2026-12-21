# Dart practices

- **Effective Dart:** Follow [Effective Dart](https://dart.dev/effective-dart). Keep related classes in the same library; group related libraries in the same folder. For large libraries, export smaller private libraries from a single top-level library.
- **Comments:** Explain why, not what. No trailing comments. Don’t document both getter and setter—document one.
- **API docs:** Add `///` doc comments to all public APIs (classes, constructors, methods, top-level functions). First sentence = concise summary ending with a period; blank line after it. Document parameters, return values, and exceptions; avoid repeating the obvious from the signature.
- **Async:** Use `Future`/`async`/`await` for one-off async work; use `Stream` for sequences of async events. Handle errors explicitly.
- **Null safety:** Sound null-safe code; avoid `!` unless the value is guaranteed non-null. Prefer null-aware operators (`?.`, `??`) over pattern matching for simple null checks (e.g. `x?.isNotEmpty ?? false` instead of `if (x case final v? when v.isNotEmpty)`).
- **Patterns:** Use pattern matching and records where they genuinely reduce complexity (destructuring, multi-branch logic). Do not use `case` patterns as a substitute for simple null-aware expressions.
- **Collection transforms:** Build a collection derived from another with `Iterable` methods (`map`, `where`, `expand`), not a collection-`for` literal. Write `equations.map((equation) => equation.toGraphFunction()).toList()`, not `[for (final equation in equations) equation.toGraphFunction()]`. Finish with `.toList()` or `.toSet()` only when the receiver needs a `List` or `Set`. Keep a plain `for` loop when each step has side effects or depends on the previous one.
- **Exceptions:** Use `try/catch` with appropriate exception types; use custom exceptions for domain-specific failures.
