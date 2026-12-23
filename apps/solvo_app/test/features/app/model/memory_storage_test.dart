import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  group('MemoryStorage', () {
    test('reads what was written until it is deleted or cleared', () async {
      final storage = MemoryStorage();
      await storage.write('a', 1);
      await storage.write('b', 2);
      await storage.write('c', 3);

      await storage.delete('a');
      expect(storage.read('a'), isNull);
      expect(storage.read('b'), 2);

      await storage.clear();
      expect(storage.read('b'), isNull);
      expect(storage.read('c'), isNull);

      await expectLater(storage.close(), completes);
    });
  });
}
