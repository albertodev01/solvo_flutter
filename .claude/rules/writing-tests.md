# Tests

Full worked examples: [../examples/tests.md](../examples/tests.md). Read that
file before writing a test file for the first time in a session.

## Structure

- Packages and apps should aim for **100% code coverage**.
- Every `.dart` file in `lib/` needs its `_test.dart` counterpart in `test/`,
  mirroring the same folder structure.
- Always create a `group` right inside `main` with the same name as the widget
  being tested.
- Create library-private mocks at the top of the file and initialize them
  inside `setUp`. Close any stream controllers in `tearDown`.
- Create a `pumpView` function only if bloc or provider setup is required;
  otherwise don't.
- When testing mocks, add `verify` wherever possible to confirm the calls were
  actually made.

## Bloc events and state

- Put `// ignore_for_file: prefer_const_constructors` at the top of event and
  state test files. Event and state classes must be constructed **without**
  `const` so equality is genuinely tested rather than short-circuited by
  canonicalization.
- For events, assert both value equality and `props` equality.
- For state, assert value equality, `props` equality, **and** `copyWith` —
  both the no-argument case and the case where every field is replaced.

## Running them

Pass `--no-pub` to speed up the run. CI runs the whole suite through `solvo_test_optimizer` instead; see [../docs/workflows.md](../docs/workflows.md).
