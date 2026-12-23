import 'package:flutter/foundation.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:solvo_app/bootstrap.dart';
import 'package:solvo_app/features/app/app.dart';

// coverage:ignore-start
/// The entry point of the Solvo application.
Future<void> main() {
  return bootstrap(
    openStorage: _openStorage,
    child: const SolvoAppView(),
  );
}

Future<Storage> _openStorage() async {
  HydratedStorageDirectory directory;

  if (kIsWeb) {
    directory = HydratedStorageDirectory.web;
  } else {
    final supportDirectory = await getApplicationSupportDirectory();
    directory = HydratedStorageDirectory(supportDirectory.path);
  }

  return await HydratedStorage.build(
    storageDirectory: directory,
  );
}
// coverage:ignore-end
