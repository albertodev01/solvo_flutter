import 'package:solvo_app/features/app/app.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// A calculation made in the past, with the tool that made it.
typedef HistoryItem = ({
  AppDestination tool,
  HistoryEntry entry,
});
