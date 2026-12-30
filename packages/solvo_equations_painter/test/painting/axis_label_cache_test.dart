import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solvo_equations_painter/src/painting/painting.dart';

void main() {
  const style = TextStyle(fontSize: 10);
  const noScaling = TextScaler.noScaling;

  late AxisLabelCache cache;

  setUp(() {
    cache = AxisLabelCache(capacity: 2);
  });

  tearDown(() {
    cache.dispose();
  });

  group('AxisLabelCache', () {
    test('lays out a label once and reuses it', () {
      final first = cache.painterFor('1', style, noScaling);
      final second = cache.painterFor('1', style, noScaling);

      expect(second, same(first));
      expect(first.width, greaterThan(0));
      expect(cache.layoutCount, 1);
      expect(cache.length, 1);
    });

    test('keeps labels apart by text, style and scale', () {
      final plain = cache.painterFor('1', style, noScaling);

      expect(
        cache.painterFor('2', style, noScaling),
        isNot(same(plain)),
      );
      expect(
        cache.painterFor('1', const TextStyle(fontSize: 12), noScaling),
        isNot(same(plain)),
      );
      expect(
        cache.painterFor('1', style, const TextScaler.linear(2)),
        isNot(same(plain)),
      );
      expect(cache.layoutCount, 4);
    });

    test('drops and disposes the least recently used label', () {
      final one = cache.painterFor('1', style, noScaling);
      final two = cache.painterFor('2', style, noScaling);
      cache
        ..painterFor('1', style, noScaling)
        ..painterFor('3', style, noScaling);

      expect(cache.length, 2);
      expect(two.debugDisposed, isTrue);
      expect(one.debugDisposed, isFalse);
      expect(cache.painterFor('1', style, noScaling), same(one));
    });

    test('dispose disposes every label', () {
      final one = cache.painterFor('1', style, noScaling);
      cache.dispose();

      expect(one.debugDisposed, isTrue);
      expect(cache.length, 0);
    });

    test('asserts a positive capacity', () {
      expect(() => AxisLabelCache(capacity: 0), throwsAssertionError);
    });
  });
}
