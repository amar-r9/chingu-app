// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$BaseStore on BaseStoreBase, Store {
  Computed<bool>? _$isLoadingComputed;

  @override
  bool get isLoading => (_$isLoadingComputed ??= Computed<bool>(
    () => super.isLoading,
    name: 'BaseStoreBase.isLoading',
  )).value;

  late final _$loadingCountAtom = Atom(
    name: 'BaseStoreBase.loadingCount',
    context: context,
  );

  @override
  int get loadingCount {
    _$loadingCountAtom.reportRead();
    return super.loadingCount;
  }

  @override
  set loadingCount(int value) {
    _$loadingCountAtom.reportWrite(value, super.loadingCount, () {
      super.loadingCount = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: 'BaseStoreBase.errorMessage',
    context: context,
  );

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$runApiAsyncAction = AsyncAction(
    'BaseStoreBase.runApi',
    context: context,
  );

  @override
  Future<T?> runApi<T>({
    required Future<T> Function() call,
    OptionalSuccessCallback<T>? onSuccess,
    OptionalErrorCallback? onError,
  }) {
    return _$runApiAsyncAction.run(
      () => super.runApi<T>(call: call, onSuccess: onSuccess, onError: onError),
    );
  }

  late final _$BaseStoreBaseActionController = ActionController(
    name: 'BaseStoreBase',
    context: context,
  );

  @override
  void clearError() {
    final _$actionInfo = _$BaseStoreBaseActionController.startAction(
      name: 'BaseStoreBase.clearError',
    );
    try {
      return super.clearError();
    } finally {
      _$BaseStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
loadingCount: ${loadingCount},
errorMessage: ${errorMessage},
isLoading: ${isLoading}
    ''';
  }
}
