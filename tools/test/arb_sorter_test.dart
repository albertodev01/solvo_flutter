import 'package:test/test.dart';

import 'utils/sandbox.dart';

void main() {
  const unsorted =
      '{"b": "B", "@old": {}, "@a": {"description": "A"}, '
      '"@@locale": "en", "a": "A"}';
  const sorted = '''
{
  "@@locale": "en",
  "a": "A",
  "@a": {
    "description": "A"
  },
  "b": "B",
  "@old": {}
}
''';

  late Sandbox sandbox;

  setUp(() => sandbox = Sandbox());
  tearDown(() => sandbox.delete());

  group('arb_sorter', () {
    test('sorts the messages, each with its entry below', () async {
      sandbox.write('l10n/app_en.arb', unsorted);

      final (:exitCode, :output) = await sandbox.run('arb_sorter', ['.']);

      expect(exitCode, 0);
      expect(output, contains('"@old"'));
      expect(output, contains('has no matching message'));
      expect(sandbox.read('l10n/app_en.arb'), sorted);
    });

    test('only lists the files to sort with --check', () async {
      sandbox
        ..write('app_en.arb', unsorted)
        ..write('app_it.arb', sorted);

      final (:exitCode, :output) = await sandbox.run('arb_sorter', [
        '--check',
        '.',
      ]);

      expect(exitCode, 1);
      expect(output, contains('1 ARB files are not sorted or formatted'));
      expect(output, contains('app_en.arb: not sorted'));
      expect(sandbox.read('app_en.arb'), unsorted);
    });

    test('tells when only the format is wrong', () async {
      sandbox.write('app_en.arb', sorted.trimRight());

      final (:exitCode, :output) = await sandbox.run('arb_sorter', [
        '--check',
        '.',
      ]);

      expect(exitCode, 1);
      expect(output, contains('app_en.arb: not formatted'));
    });

    test('passes when the files are sorted, without hidden folders', () async {
      sandbox
        ..write('app_en.arb', sorted)
        ..write('.dart_tool/app_en.arb', unsorted);

      final (:exitCode, :output) = await sandbox.run('arb_sorter', [
        '--check',
        '.',
      ]);

      expect(exitCode, 0);
      expect(output, contains('1 ARB files are sorted'));
    });

    test('fails without a JSON object, a folder or arguments', () async {
      sandbox.write('app_en.arb', '[]');

      final list = await sandbox.run('arb_sorter', ['.']);
      expect(list.exitCode, 1);
      expect(list.output, contains('does not contain a JSON object'));

      final missing = await sandbox.run('arb_sorter', ['missing']);
      expect(missing.exitCode, 1);
      expect(missing.output, contains('"missing" does not exist'));

      final usage = await sandbox.run('arb_sorter', ['--check']);
      expect(usage.exitCode, 64);
      expect(usage.output, contains('Usage:'));
    });
  });
}
