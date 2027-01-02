import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solvo_app/features/plot/bloc/plot_event.dart';
import 'package:solvo_app/features/plot/bloc/plot_state.dart';
import 'package:solvo_app/features/plot/model/plot_function.dart';
import 'package:solvo_app/features/plot/model/plot_trace.dart';

/// {@template plot_bloc}
/// Keeps the functions of the plot and the point the user is reading.
///
/// Changing the traced function removes the trace, which would otherwise be
/// left where the curve no longer is.
/// {@endtemplate}
class PlotBloc extends Bloc<PlotEvent, PlotState> {
  /// {@macro plot_bloc}
  new() : super(const PlotState()) {
    on<PlotFunctionAdded>(_onFunctionAdded);
    on<PlotFunctionEdited>(_onFunctionEdited);
    on<PlotFunctionVisibilityToggled>(_onFunctionVisibilityToggled);
    on<PlotFunctionRemoved>(_onFunctionRemoved);
    on<PlotEmptyFunctionsRemoved>(_onEmptyFunctionsRemoved);
    on<PlotTapped>(_onTapped);
  }

  void _onFunctionAdded(PlotFunctionAdded event, Emitter<PlotState> emit) {
    if (state.isFull) {
      return;
    }

    final function = PlotFunction(
      id: state.nextId,
      text: event.text,
      colorIndex: _nextColorIndex(),
    );

    emit(
      state.copyWith(
        functions: [...state.functions, function],
        nextId: state.nextId + 1,
      ),
    );
  }

  void _onFunctionEdited(PlotFunctionEdited event, Emitter<PlotState> emit) {
    emit(
      _updated(
        event.id,
        (function) => function.withText(event.text),
      ),
    );
  }

  void _onFunctionVisibilityToggled(
    PlotFunctionVisibilityToggled event,
    Emitter<PlotState> emit,
  ) {
    emit(
      _updated(
        event.id,
        (function) => function.withVisibility(isVisible: !function.isVisible),
      ),
    );
  }

  void _onFunctionRemoved(PlotFunctionRemoved event, Emitter<PlotState> emit) {
    final newFunctions = state.functions
        .where((function) => function.id != event.id)
        .toList();

    emit(
      state.copyWith(
        functions: newFunctions,
        trace: () => _traceWithout(event.id),
      ),
    );
  }

  void _onEmptyFunctionsRemoved(
    PlotEmptyFunctionsRemoved event,
    Emitter<PlotState> emit,
  ) {
    emit(
      state.copyWith(
        functions: state.functions
            .where((function) => function.text.trim().isNotEmpty)
            .toList(),
      ),
    );
  }

  void _onTapped(PlotTapped event, Emitter<PlotState> emit) {
    emit(
      state.copyWith(
        trace: () => PlotTrace.nearest(
          functions: state.functions,
          target: event.position,
          tolerance: event.tolerance,
        ),
      ),
    );
  }

  PlotState _updated(int id, PlotFunction Function(PlotFunction) update) {
    return state.copyWith(
      functions: state.functions
          .map((function) => function.id == id ? update(function) : function)
          .toList(),
      trace: () => _traceWithout(id),
    );
  }

  PlotTrace? _traceWithout(int id) {
    return state.trace?.functionId == id ? null : state.trace;
  }

  /// The first color that no function has. There is always one, because there
  /// are as many colors as functions.
  int _nextColorIndex() {
    final used = state.functions.map((function) => function.colorIndex).toSet();

    return Iterable<int>.generate(
      PlotFunction.maxCount,
    ).firstWhere((index) => !used.contains(index));
  }
}
