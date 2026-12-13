// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$PlaceStore on PlaceStoreBase, Store {
  late final _$cityAtom = Atom(name: 'PlaceStoreBase.city', context: context);

  @override
  String? get city {
    _$cityAtom.reportRead();
    return super.city;
  }

  @override
  set city(String? value) {
    _$cityAtom.reportWrite(value, super.city, () {
      super.city = value;
    });
  }

  late final _$loadedAtom = Atom(
    name: 'PlaceStoreBase.loaded',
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

  late final _$busyAtom = Atom(name: 'PlaceStoreBase.busy', context: context);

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

  late final _$loadAsyncAction = AsyncAction(
    'PlaceStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$saveAsyncAction = AsyncAction(
    'PlaceStoreBase.save',
    context: context,
  );

  @override
  Future<void> save(String? value) {
    return _$saveAsyncAction.run(() => super.save(value));
  }

  late final _$PlaceStoreBaseActionController = ActionController(
    name: 'PlaceStoreBase',
    context: context,
  );

  @override
  void reset() {
    final _$actionInfo = _$PlaceStoreBaseActionController.startAction(
      name: 'PlaceStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$PlaceStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
city: ${city},
loaded: ${loaded},
busy: ${busy}
    ''';
  }
}
