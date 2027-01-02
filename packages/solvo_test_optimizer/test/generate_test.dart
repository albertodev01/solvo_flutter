import 'dart:io';

import 'package:solvo_test_optimizer/src/generate.dart';
import 'package:test/test.dart';

void main() {
  group('generate', () {
    late Directory previousCwd;
    late Directory sandbox;

    setUp(() {
      previousCwd = Directory.current;
      sandbox = Directory.systemTemp.createTempSync(
        'solvo_test_optimizer',
      );
      Directory.current = sandbox;
    });

    tearDown(() {
      Directory.current = previousCwd;
      sandbox.deleteSync(recursive: true);
    });

    test('throws when test/ directory is missing', () async {
      await expectLater(
        generate(),
        throwsA(
          isA<FileSystemException>().having(
            (error) => error.path,
            'path',
            'test',
          ),
        ),
      );
    });

    test('aggregates *_test.dart files in deterministic order', () async {
      Directory('test').createSync();
      File('test/b_test.dart').writeAsStringSync('void main() {}');
      File('test/a_test.dart').writeAsStringSync('void main() {}');
      Directory('test/nested').createSync();
      File('test/nested/c_test.dart').writeAsStringSync('void main() {}');
      File('test/helper.dart').writeAsStringSync('void main() {}');

      final outputPath = await generate();

      expect(outputPath, equals('test/.test_optimizer.dart'));
      final content = File(outputPath).readAsStringSync();

      expect(
        content,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
      expect(content, contains("import 'a_test.dart' as test_0;"));
      expect(content, contains("import 'b_test.dart' as test_1;"));
      expect(content, contains("import 'nested/c_test.dart' as test_2;"));
      expect(content, isNot(contains('helper.dart')));
      expect(content, contains("group('a', test_0.main);"));
      expect(content, contains("group('b', test_1.main);"));
      expect(content, contains("group('nested > c', test_2.main);"));
    });

    test('skips a previously generated .test_optimizer.dart', () async {
      Directory('test').createSync();
      File('test/foo_test.dart').writeAsStringSync('void main() {}');
      File('test/.test_optimizer.dart').writeAsStringSync('// stale');

      await generate();

      final content = File('test/.test_optimizer.dart').readAsStringSync();
      expect(content, contains("import 'foo_test.dart' as test_0;"));
      expect(content, isNot(contains(".test_optimizer.dart' as test_")));
    });
  });
}
