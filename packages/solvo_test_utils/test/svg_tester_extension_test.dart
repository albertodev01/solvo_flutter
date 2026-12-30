import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_test_utils/src/goldens/svg_tester_extension.dart';

const _svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">
  <rect width="10" height="10" fill="#000000"/>
</svg>
''';

/// Counts how many times the picture is read.
class _FakeAssetBundle extends CachingAssetBundle {
  var loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    return ByteData.sublistView(utf8.encode(_svg));
  }
}

void main() {
  group('SvgTesterExtension', () {
    late _FakeAssetBundle bundle;

    setUp(() {
      bundle = _FakeAssetBundle();
      svg.cache.clear();
    });

    testWidgets('draws every picture on screen', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              SvgPicture.asset('a.svg', bundle: bundle, width: 10, height: 10),
              SvgPicture.asset('b.svg', bundle: bundle, width: 10, height: 10),
            ],
          ),
        ),
      );

      await tester.loadSvgPictures();

      expect(bundle.loads, greaterThanOrEqualTo(2));
      expect(svg.cache.count, 2);
    });

    testWidgets('does nothing without pictures', (tester) async {
      await tester.pumpWidget(const SizedBox());

      await tester.loadSvgPictures();

      expect(svg.cache.count, 0);
    });
  });
}
