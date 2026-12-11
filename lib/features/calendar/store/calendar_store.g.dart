// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$CalendarStore on CalendarStoreBase, Store {
  late final _$connectedAtom = Atom(
    name: 'CalendarStoreBase.connected',
    context: context,
  );

  @override
  bool get connected {
    _$connectedAtom.reportRead();
    return super.connected;
  }

  @override
  set connected(bool value) {
    _$connectedAtom.reportWrite(value, super.connected, () {
      super.connected = value;
    });
  }

  late final _$busyAtom = Atom(
    name: 'CalendarStoreBase.busy',
    context: context,
  );

  @override
  bool get busy {
    _$busyAtom.reportRead();
    return super.busy;
  }

  @override
  set busy(bool value) {
    _$busyAtom.reportWrite(value, super.busy, () {
      super.busy = value;
    });
  }

  late final _$errorAtom = Atom(
    name: 'CalendarStoreBase.error',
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

  late final _$loadAsyncAction = AsyncAction(
    'CalendarStoreBase.load',
    context: context,
  );

  @override
  Future<void> load(String userId) {
    return _$loadAsyncAction.run(() => super.load(userId));
  }

  late final _$connectAsyncAction = AsyncAction(
    'CalendarStoreBase.connect',
    context: context,
  );

  @override
  Future<bool> connect() {
    return _$connectAsyncAction.run(() => super.connect());
  }

  late final _$disconnectAsyncAction = AsyncAction(
    'CalendarStoreBase.disconnect',
    context: context,
  );

  @override
  Future<void> disconnect() {
    return _$disconnectAsyncAction.run(() => super.disconnect());
  }

  late final _$CalendarStoreBaseActionController = ActionController(
    name: 'CalendarStoreBase',
    context: context,
  );

  @override
  void reset() {
    final _$actionInfo = _$CalendarStoreBaseActionController.startAction(
      name: 'CalendarStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$CalendarStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
connected: ${connected},
busy: ${busy},
error: ${error}
    ''';
  }
}
