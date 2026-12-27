// Built without const so equality is tested rather than canonicalized.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/home/home.dart';

void main() {
  group('HistoryStarted', () {
    test('supports value equality', () {
      expect(HistoryStarted(), equals(HistoryStarted()));
    });

    test('props are correct', () {
      expect(HistoryStarted().props, <Object?>[]);
    });
  });

  group('HistoryCleared', () {
    test('supports value equality', () {
      expect(HistoryCleared(), equals(HistoryCleared()));
    });

    test('props are correct', () {
      expect(HistoryCleared().props, <Object?>[]);
    });
  });
}
