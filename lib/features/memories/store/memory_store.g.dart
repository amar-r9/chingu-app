// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MemoryStore on MemoryStoreBase, Store {
  late final _$memoriesAtom = Atom(
    name: 'MemoryStoreBase.memories',
    context: context,
  );

  @override
  ObservableList<Memory> get memories {
    _$memoriesAtom.reportRead();
    return super.memories;
  }

  @override
  set memories(ObservableList<Memory> value) {
    _$memoriesAtom.reportWrite(value, super.memories, () {
      super.memories = value;
    });
  }

  late final _$loadingAtom = Atom(
    name: 'MemoryStoreBase.loading',
    context: context,
  );

  @override
  bool get loading {
    _$loadingAtom.reportRead();
    return super.loading;
  }

  @override
  set loading(bool value) {
    _$loadingAtom.reportWrite(value, super.loading, () {
      super.loading = value;
    });
  }

  late final _$loadedAtom = Atom(
    name: 'MemoryStoreBase.loaded',
    context: context,
  );

  @override
  bool get loaded {
    _$loadedAtom.reportRead();
    return super.loaded;
  }

  @override
  set loaded(bool value) {
    _$loadedAtom.reportWrite(value, super.loaded, () {
      super.loaded = value;
    });
  }

  late final _$errorAtom = Atom(
    name: 'MemoryStoreBase.error',
    context: context,
  );

  @override
  String? get error {
    _$errorAtom.reportRead();
    return super.error;
  }

  @override
  set error(String? value) {
    _$errorAtom.reportWrite(value, super.error, () {
      super.error = value;
    });
  }

  late final _$pausedAtom = Atom(
    name: 'MemoryStoreBase.paused',
    context: context,
  );

  @override
  bool get paused {
    _$pausedAtom.reportRead();
    return super.paused;
  }

  @override
  set paused(bool value) {
    _$pausedAtom.reportWrite(value, super.paused, () {
      super.paused = value;
    });
  }

  late final _$pauseBusyAtom = Atom(
    name: 'MemoryStoreBase.pauseBusy',
    context: context,
  );

  @override
  bool get pauseBusy {
    _$pauseBusyAtom.reportRead();
    return super.pauseBusy;
  }

  @override
  set pauseBusy(bool value) {
    _$pauseBusyAtom.reportWrite(value, super.pauseBusy, () {
      super.pauseBusy = value;
    });
  }

  late final _$loadSettingsAsyncAction = AsyncAction(
    'MemoryStoreBase.loadSettings',
    context: context,
  );

  @override
  Future<void> loadSettings() {
    return _$loadSettingsAsyncAction.run(() => super.loadSettings());
  }

  late final _$setPausedAsyncAction = AsyncAction(
    'MemoryStoreBase.setPaused',
    context: context,
  );

  @override
  Future<void> setPaused(bool value) {
    return _$setPausedAsyncAction.run(() => super.setPaused(value));
  }

  late final _$loadAsyncAction = AsyncAction(
    'MemoryStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$editAsyncAction = AsyncAction(
    'MemoryStoreBase.edit',
    context: context,
  );

  @override
  Future<void> edit(Memory memory, String text) {
    return _$editAsyncAction.run(() => super.edit(memory, text));
  }

  late final _$forgetAsyncAction = AsyncAction(
    'MemoryStoreBase.forget',
    context: context,
  );

  @override
  Future<void> forget(Memory memory) {
    return _$forgetAsyncAction.run(() => super.forget(memory));
  }

  late final _$forgetAllAsyncAction = AsyncAction(
    'MemoryStoreBase.forgetAll',
    context: context,
  );

  @override
  Future<void> forgetAll() {
    return _$forgetAllAsyncAction.run(() => super.forgetAll());
  }

  late final _$deleteAllDataAsyncAction = AsyncAction(
    'MemoryStoreBase.deleteAllData',
    context: context,
  );

  @override
  Future<void> deleteAllData() {
    return _$deleteAllDataAsyncAction.run(() => super.deleteAllData());
  }

  late final _$MemoryStoreBaseActionController = ActionController(
    name: 'MemoryStoreBase',
    context: context,
  );

  @override
  void reset() {
    final _$actionInfo = _$MemoryStoreBaseActionController.startAction(
      name: 'MemoryStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$MemoryStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
memories: ${memories},
loading: ${loading},
loaded: ${loaded},
error: ${error},
paused: ${paused},
pauseBusy: ${pauseBusy}
    ''';
  }
}
