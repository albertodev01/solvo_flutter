import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/app/app.dart';

/// Creates the objects shared by the whole application, provides them above
/// [child] and starts the application.
void bootstrap({required Widget child}) {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppRouter>(create: (_) => AppRouter()),
      ],
      child: child,
    ),
  );
}
