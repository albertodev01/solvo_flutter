# Documentation

- Write `///` comments for public APIs, and preferably for private ones, before any annotation.
- The first sentence is a concise, user-focused summary that ends with a period, followed by a blank line.
- Explain why, not what. Describe parameters, return values and exceptions when they aren't obvious, and add code samples where they help. Don't restate the name or the signature.
- Be brief and clear: no jargon or unnecessary acronyms, consistent terminology, backticks for code, little Markdown, no HTML.
- Document only one of a getter and its setter.
- When only doc comments need an import, such as the bloc in the files of its events and state, write `/// @docImport '<uri>';` above `library;` at the top of the file instead of a normal import. The analyzer doesn't report the normal one as unused.
