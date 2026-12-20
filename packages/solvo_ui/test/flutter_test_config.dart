import 'dart:async';

import 'package:solvo_test_utils/solvo_test_utils.dart';

/// Runs every test in `test/` with a golden comparator that tolerates tiny,
/// platform-dependent rendering differences.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TolerantGoldenFileComparator.use();
  await testMain();
}
