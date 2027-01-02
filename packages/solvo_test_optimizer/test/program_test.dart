import 'dart:io';

import 'package:test/fake.dart';
import 'package:test/test.dart';

import '../bin/test.dart';

/// Writes to a buffer, instead of showing the text.
class _FakeStderr extends Fake implements Stdout {
  new(this._buffer);

  final StringBuffer _buffer;

  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);
}

void main() {
  group('program', () {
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

    test('says why the file was not generated', () async {
      final errors = StringBuffer();

      final code = await IOOverrides.runZoned(
        () => program(const []),
        stderr: () => _FakeStderr(errors),
      );

      expect(code, 1);
      expect(errors.toString(), contains('Test directory not found'));
      expect(errors.toString(), contains('generate.dart'));
    });
  });
}
