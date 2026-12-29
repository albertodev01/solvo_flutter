import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/core/graph/graph.dart';

void main() {
  group('PlanePointExtension', () {
    test('keeps both coordinates', () {
      expect((x: 1.0, y: -2.0).toOffset(), const Offset(1, -2));
    });
  });
}
