# Solvo Test Utils

Shared test helpers for the Solvo workspace. Add it under `dev_dependencies` only; it depends on `flutter_test` and `flutter_svg`, and must never reach production code.

```yaml
dev_dependencies:
  solvo_test_utils:
    path: ../solvo_test_utils
```

## Tolerant goldens

Golden images generated on a developer machine can be a few pixels off on the CI runner, because different macOS versions anti-alias edges slightly differently. `TolerantGoldenFileComparator` lets a golden pass when at most `maxDifferentPixels` pixels differ (32 by default). The tolerance is a pixel count rather than a percentage because the noise is a handful of pixels whatever the size of the image. Images of different sizes always fail.

To use it for every test in a package, create `test/flutter_test_config.dart`:

```dart
import 'dart:async';

import 'package:solvo_test_utils/solvo_test_utils.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TolerantGoldenFileComparator.use();
  await testMain();
}
```

Pass `maxDifferentPixels` to `TolerantGoldenFileComparator.use` to change the tolerance. Golden paths keep resolving from the folder `flutter test` chose, so they work the same when a file runs alone and through `solvo_test_optimizer`.

## SVG pictures in goldens

Assets are read outside of the fake time of the tests, so the SVG pictures of a golden would be missing. Call `loadSvgPictures` before comparing it:

```dart
await tester.loadSvgPictures();

await expectLater(
  find.byType(MyWidget),
  matchesGoldenFile('golden/my_widget.png'),
);
```
