# Documentation

- **Tool:** Use `dartdoc`-style comments (`///`) for public (and preferably private) APIs.
- **Placement:** Doc comment before the declaration; place doc comments before annotations.
- **Summary:** First sentence = concise, user-focused summary, ending with a period. Blank line after the summary.
- **Content:** Explain parameters, return values, and exceptions. Add code samples where they help. Avoid repeating the name or signature.
- **Philosophy:** Explain why, not what. Write for the reader; use consistent terminology. No redundant docs that only restate the obvious.
- **Style:** Brief and clear; avoid jargon and unnecessary acronyms. Use backticks for code; use Markdown sparingly, no HTML.
- **Getters/setters:** Document only one of the pair.

Reference: [Effective Dart: Documentation](https://dart.dev/effective-dart/documentation).
