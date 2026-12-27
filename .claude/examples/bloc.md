# Bloc examples

Canonical bloc event and state code for this monorepo. The rules these
illustrate are in
[../rules/state-management-bloc.md](../rules/state-management-bloc.md) — read
this file when you need a full worked example to copy.

## Event classes

A sealed base class extending `Equatable` that does **not** override `props`;
each variant overrides `props` with its own fields.

```dart
/// {@template my_base_event}
/// Base event class for the [MyBloc] bloc.
/// {@endtemplate}
sealed class MyBaseEvent extends Equatable {
  /// {@macro my_base_event}
  const new();
}

/// {@template my_base_initialized}
/// Event called to initialize the bloc.
/// {@endtemplate}
class MyBaseInitialized extends MyBaseEvent {
  /// {@macro my_base_initialized}
  const new();

  @override
  List<Object?> get props => [];
}
```

## State class

Extends `Equatable`, defines `copyWith`, and exposes ready-to-use values for
the UI.

```dart
/// {@template my_state}
/// The state of the [MyBloc] bloc.
/// {@endtemplate}
class MyState extends Equatable {
  /// {@macro my_state}
  const new({
    this.isInitialized = false,
  });

  /// Whether the bloc has been initialized or not.
  final bool isInitialized;

  /// Creates a copy of this object with the given fields replaced.
  MyState copyWith({
    bool? isInitialized,
  }) {
    return MyState(
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  List<Object?> get props => [
    isInitialized,
  ];
}
```

## Bloc that follows a repository

When a bloc shows data that others change, the repository exposes the current
value and a stream of changes. The bloc emits the first, then follows the
second with `emit.forEach`, which cancels the subscription when the bloc
closes. Here `MyState` has a list of `items`.

```dart
class MyBloc extends Bloc<MyBaseEvent, MyState> {
  /// {@macro my_bloc}
  new({
    required this._myRepository,
  }) : super(const MyState()) {
    on<MyBaseInitialized>(_onInitialized);
  }

  final MyRepository _myRepository;

  Future<void> _onInitialized(
    MyBaseInitialized event,
    Emitter<MyState> emit,
  ) {
    emit(state.copyWith(items: _myRepository.items));

    return emit.forEach(
      _myRepository.changes,
      onData: (items) => state.copyWith(items: items),
    );
  }
}
```

`HistoryBloc` in `solvo_app` is the real one. Its test mocks the repository
and drives `changes` with a `StreamController`.
