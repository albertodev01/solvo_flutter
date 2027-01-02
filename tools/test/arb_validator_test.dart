import 'package:test/test.dart';

import 'utils/sandbox.dart';

void main() {
  const english =
      '{"@@locale": "en", "a": "A", "@a": {"description": "First"}}';

  late Sandbox sandbox;

  setUp(() => sandbox = Sandbox());
  tearDown(() => sandbox.delete());

  Future<void> expectProblem(String problem) async {
    final (:exitCode, :output) = await sandbox.run('arb_validator', ['.']);

    expect(exitCode, 1, reason: output);
    expect(output, contains(problem));
  }

  group('arb_validator', () {
    test('passes when the languages have the same messages', () async {
      sandbox
        ..write('app_en.arb', english)
        ..write('app_it.arb', '{"@@locale": "it", "a": "A"}');

      final (:exitCode, :output) = await sandbox.run('arb_validator', ['.']);

      expect(exitCode, 0, reason: output);
      expect(output, contains('2 ARB files are valid'));
    });

    test('finds the messages that another language does not have', () async {
      sandbox
        ..write('app_en.arb', english)
        ..write('app_it.arb', '{"@@locale": "it"}');

      await expectProblem('has 1 missing keys: a');
    });

    test('finds the messages that English does not have', () async {
      sandbox
        ..write('app_en.arb', english)
        ..write('app_it.arb', '{"@@locale": "it", "a": "A", "b": "B"}');

      await expectProblem('has keys that are not in the English file: b');
    });

    test('finds the English messages without a description', () async {
      sandbox.write(
        'app_en.arb',
        '{"@@locale": "en", "a": "A", "b": "B", "@b": {"description": " "}}',
      );

      await expectProblem('"a" has no "@a" entry');
      await expectProblem('"@b" has no description');
    });

    test('needs exactly one English file in each folder', () async {
      sandbox.write('l10n/app_it.arb', '{"@@locale": "it"}');
      await expectProblem('there is no English (en) ARB file');

      sandbox
        ..write('l10n/app_en.arb', english)
        ..write('l10n/other_en.arb', english);
      await expectProblem('there are 2 English ARB files');
    });

    test('fails without files, a JSON object, a folder or arguments', () async {
      await expectProblem('does not contain any ARB file');

      sandbox.write('app_en.arb', '[]');
      await expectProblem('does not contain a JSON object');

      final missing = await sandbox.run('arb_validator', ['missing']);
      expect(missing.exitCode, 1);
      expect(missing.output, contains('"missing" does not exist'));

      final usage = await sandbox.run('arb_validator');
      expect(usage.exitCode, 64);
      expect(usage.output, contains('Usage:'));
    });
  });
}
