# Tests

## Structure

- Packages and apps should aim for **100% code coverage**.
- Every `.dart` file in `lib/` needs its `_test.dart` counterpart in `test/`,
  mirroring the same folder structure. In packages, leave out `src/`:
  `lib/src/theme/solvo_theme.dart` is tested in
  `test/theme/solvo_theme_test.dart`.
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

## Goldens

- Keep their test file at the root of `test/` and the images in `test/golden/`,
  so that the paths also resolve under `solvo_test_optimizer`.
- Add `solvo_test_utils` under `dev_dependencies`, and call
  `TolerantGoldenFileComparator.use()` in `test/flutter_test_config.dart`.
- With SVGs on screen, call `tester.loadSvgPictures()` before comparing.
- Texts are blocks, because tests don't load the fonts.
- A refactor must not change any image. After changing the interface on purpose,
  run the file with `--update-goldens` on macOS and look at the new images.
