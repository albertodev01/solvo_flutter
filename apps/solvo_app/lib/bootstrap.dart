import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:solvo_app/app/app.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// Creates the objects shared by the whole application, provides them above
/// [child] and starts the application.
///
/// The storage returned by [openStorage] is where hydrated blocs save their
/// state, and the [HistoryRepository] saves the calculations. When it can't be
/// opened, for example because another window of the application is using it,
/// everything is only kept in memory.
Future<void> bootstrap({
  required AsyncValueGetter<Storage> openStorage,
  required Widget child,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await _openOrFallback(openStorage);
  HydratedBloc.storage = storage;

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppRouter>(create: (_) => AppRouter()),
        RepositoryProvider<HistoryRepository>(
          create: (_) => HistoryRepository(
            storage: storage,
            onSaveError: (error, stackTrace) {
              _report(error, stackTrace, 'while saving the history');
            },
          ),
          dispose: (repository) => repository.close(),
        ),
      ],
      child: child,
    ),
  );
}

Future<Storage> _openOrFallback(AsyncValueGetter<Storage> openStorage) async {
  try {
    return await openStorage();
  } on Object catch (error, stackTrace) {
    _report(error, stackTrace, 'while opening the storage of the device');
    return MemoryStorage();
  }
}

/// Reports an [error] that doesn't stop the application. The [context] says
/// when it happened.
void _report(Object error, StackTrace stackTrace, String context) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'solvo_app',
      context: ErrorDescription(context),
    ),
  );
}
