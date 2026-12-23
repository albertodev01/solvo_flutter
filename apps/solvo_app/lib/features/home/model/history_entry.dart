import 'package:solvo_app/features/app/app.dart';

/// A calculation made in the past, as shown on the home page.
typedef HistoryEntry = ({
  AppDestination tool,
  String input,
  String result,
});
