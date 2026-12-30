# Solvo History Repository

Keeps the 10 most recent calculations of the Solvo application and saves them on the device. It is a Dart package with no user interface: `solvo_app` shows the history on its home page.

```dart
final repository = HistoryRepository(
  storage: HydratedBloc.storage,
  onSaveError: (error, stackTrace) => print('$error\n$stackTrace'),
);

await repository.add(
  const HistoryEntry(
    tool: 'integral',
    input: '∫ x·sin(x) dx, [0, π]',
    result: '≈ 3.1415942768',
    parameters: {'f': 'x*sin(x)', 'a': '0', 'b': 'pi'},
  ),
);

repository.entries; // From the newest to the oldest
repository.changes; // Emits the new list after every change
```

The repository uses the `Storage` of `hydrated_bloc`, which works on every platform, so the application opens a single storage for its blocs and for the history. An entry only has strings: `input` and `result` are what the user sees, while `parameters` has what the tool needs to repeat the calculation.

> Adding an entry with the same `tool` and `input` as another one replaces it.
