// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:solvo_history_repository/solvo_history_repository.dart';
import 'package:test/test.dart';

void main() {
  HistoryEntry createEntry({String result = '-1, 1'}) {
    return HistoryEntry(
      tool: 'polynomial',
      input: 'x^2 - 1 = 0',
      result: result,
      parameters: const {'c': '1,0,-1'},
    );
  }

  const json = {
    'tool': 'polynomial',
    'input': 'x^2 - 1 = 0',
    'result': '-1, 1',
    'parameters': {'c': '1,0,-1'},
  };

  group('HistoryEntry', () {
    test('supports value equality', () {
      expect(createEntry(), equals(createEntry()));
      expect(createEntry(), isNot(createEntry(result: '1')));
    });

    test('props are correct', () {
      expect(createEntry().props, [
        'polynomial',
        'x^2 - 1 = 0',
        '-1, 1',
        {'c': '1,0,-1'},
      ]);
    });

    test('has no parameters by default', () {
      final entry = HistoryEntry(tool: 'matrix', input: '[1]', result: '1');

      expect(entry.parameters, isEmpty);
    });

    test('converts to JSON and back', () {
      expect(createEntry().toJson(), json);
      expect(HistoryEntry.tryFromJson(json), createEntry());
    });

    test('reads the untyped maps returned by the storage', () {
      final untyped = <dynamic, dynamic>{
        ...json,
        'parameters': <dynamic, dynamic>{'c': '1,0,-1'},
      };

      expect(HistoryEntry.tryFromJson(untyped), createEntry());
    });

    test('is null when the JSON is not valid', () {
      expect(HistoryEntry.tryFromJson(null), isNull);
      expect(HistoryEntry.tryFromJson('polynomial'), isNull);
      expect(HistoryEntry.tryFromJson({...json, 'result': 1}), isNull);
      expect(HistoryEntry.tryFromJson({...json}..remove('input')), isNull);
      expect(HistoryEntry.tryFromJson({...json, 'parameters': 'c'}), isNull);
    });
  });
}
