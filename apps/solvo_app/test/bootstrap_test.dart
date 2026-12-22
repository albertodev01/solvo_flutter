import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solvo_app/bootstrap.dart';
import 'package:solvo_app/features/app/app.dart';

void main() {
  group('bootstrap', () {
    testWidgets('provides the router above the application', (tester) async {
      AppRouter? router;

      bootstrap(
        child: Builder(
          builder: (context) {
            router = context.read<AppRouter>();
            return const SizedBox.shrink();
          },
        ),
      );
      await tester.pump();

      expect(router, isNotNull);
    });
  });
}
