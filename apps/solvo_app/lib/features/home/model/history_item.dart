import 'package:solvo_app/core/navigation/navigation.dart';
import 'package:solvo_history_repository/solvo_history_repository.dart';

/// A calculation made in the past, with the tool that made it.
typedef HistoryItem = ({
  AppDestination tool,
  HistoryEntry entry,
});
