/// @docImport 'package:solvo_app/features/home/bloc/history_bloc.dart';
library;

import 'package:equatable/equatable.dart';
import 'package:solvo_app/features/home/model/history_item.dart';

/// {@template history_state}
/// The state of the [HistoryBloc] bloc.
/// {@endtemplate}
class HistoryState extends Equatable {
  /// {@macro history_state}
  const new({
    this.items = const [],
  });

  /// The past calculations, from the newest to the oldest.
  final List<HistoryItem> items;

  /// Creates a copy of this object with the given fields replaced.
  HistoryState copyWith({
    List<HistoryItem>? items,
  }) {
    return HistoryState(
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
    items,
  ];
}
