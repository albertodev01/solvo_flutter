import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_test_utils/src/goldens/tolerant_golden_file_comparator.dart';

/// Encodes a white [width] x [height] PNG whose first [blackPixels] pixels
/// are black.
Future<Uint8List> _png({
  int width = 20,
  int height = 10,
  int blackPixels = 0,
}) async {
  final rgba = Uint8List(width * height * 4)
    ..fillRange(0, width * height * 4, 255);

  for (var pixel = 0; pixel < blackPixels; pixel++) {
    rgba.fillRange(pixel * 4, pixel * 4 + 3, 0);
  }

  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final codec = await descriptor.instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  final png = await image.toByteData(format: ui.ImageByteFormat.png);

  image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();

  return png!.buffer.asUint8List();
}

class _FakeGoldenFileComparator extends Fake implements GoldenFileComparator;

void main() {
  group('TolerantGoldenFileComparator', () {
    final golden = Uri.parse('golden.png');
    late Directory directory;
    late TolerantGoldenFileComparator comparator;

    setUp(() async {
      directory = Directory.systemTemp.createTempSync('tolerant_goldens');
      File('${directory.path}/golden.png').writeAsBytesSync(await _png());
      comparator = TolerantGoldenFileComparator(
        directory.uri.resolve('fake_test.dart'),
        maxDifferentPixels: 3,
      );
    });

    tearDown(() {
      directory.deleteSync(recursive: true);
    });

    test('defaults to 32 pixels', () {
      expect(
        TolerantGoldenFileComparator(directory.uri).maxDifferentPixels,
        TolerantGoldenFileComparator.defaultMaxDifferentPixels,
      );
      expect(TolerantGoldenFileComparator.defaultMaxDifferentPixels, 32);
    });

    test('passes identical images', () async {
      expect(await comparator.compare(await _png(), golden), isTrue);
    });

    test('passes when at most maxDifferentPixels pixels differ', () async {
      expect(
        await comparator.compare(await _png(blackPixels: 3), golden),
        isTrue,
      );
    });

    test('fails when more than maxDifferentPixels pixels differ', () async {
      final image = await _png(blackPixels: 4);

      await expectLater(
        comparator.compare(image, golden),
        throwsA(
          isA<FlutterError>().having(
            (error) => error.message,
            'message',
            contains('4px diff detected'),
          ),
        ),
      );
      expect(Directory('${directory.path}/failures').existsSync(), isTrue);
    });

    test('fails when the sizes differ', () async {
      final image = await _png(width: 21);

      await expectLater(
        comparator.compare(image, golden),
        throwsA(isA<FlutterError>()),
      );
    });
  });

  group('TolerantGoldenFileComparator.use', () {
    late GoldenFileComparator original;

    setUp(() {
      original = goldenFileComparator;
    });

    tearDown(() {
      goldenFileComparator = original;
    });

    test('replaces a local comparator and keeps its folder', () {
      final local = LocalFileComparator(Uri.file('/project/test/a_test.dart'));
      goldenFileComparator = local;

      TolerantGoldenFileComparator.use(maxDifferentPixels: 5);

      expect(
        goldenFileComparator,
        isA<TolerantGoldenFileComparator>()
            .having((c) => c.basedir, 'basedir', local.basedir)
            .having((c) => c.maxDifferentPixels, 'maxDifferentPixels', 5),
      );
    });

    test('uses the default tolerance', () {
      goldenFileComparator = LocalFileComparator(
        Uri.file('/project/test/a_test.dart'),
      );

      TolerantGoldenFileComparator.use();

      expect(
        goldenFileComparator,
        isA<TolerantGoldenFileComparator>().having(
          (c) => c.maxDifferentPixels,
          'maxDifferentPixels',
          TolerantGoldenFileComparator.defaultMaxDifferentPixels,
        ),
      );
    });

    test('leaves other comparators unchanged', () {
      final other = _FakeGoldenFileComparator();
      goldenFileComparator = other;

      TolerantGoldenFileComparator.use();

      expect(goldenFileComparator, same(other));
    });
  });
}
