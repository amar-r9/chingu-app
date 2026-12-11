// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AuthStore on AuthStoreBase, Store {
  Computed<bool>? _$isSignedInComputed;

  @override
  bool get isSignedIn => (_$isSignedInComputed ??= Computed<bool>(
    () => super.isSignedIn,
    name: 'AuthStoreBase.isSignedIn',
  )).value;

  late final _$userAtom = Atom(name: 'AuthStoreBase.user', context: context);

  @override
  ChinguUser? get user {
    _$userAtom.reportRead();
    return super.user;
  }

  @override
  set user(ChinguUser? value) {
    _$userAtom.reportWrite(value, super.user, () {
      super.user = value;
    });
  }

  late final _$signingInAtom = Atom(
    name: 'AuthStoreBase.signingIn',
    context: context,
  );

  @override
  bool get signingIn {
    _$signingInAtom.reportRead();
    return super.signingIn;
  }

  @override
  set signingIn(bool value) {
    _$signingInAtom.reportWrite(value, super.signingIn, () {
      super.signingIn = value;
    });
  }

  late final _$errorAtom = Atom(name: 'AuthStoreBase.error', context: context);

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

  late final _$restoreSessionAsyncAction = AsyncAction(
    'AuthStoreBase.restoreSession',
    context: context,
  );

  @override
  Future<void> restoreSession() {
    return _$restoreSessionAsyncAction.run(() => super.restoreSession());
  }

  late final _$signInWithGoogleAsyncAction = AsyncAction(
    'AuthStoreBase.signInWithGoogle',
    context: context,
  );

  @override
  Future<bool> signInWithGoogle() {
    return _$signInWithGoogleAsyncAction.run(() => super.signInWithGoogle());
  }

  late final _$signOutAsyncAction = AsyncAction(
    'AuthStoreBase.signOut',
    context: context,
  );

  @override
  Future<void> signOut() {
    return _$signOutAsyncAction.run(() => super.signOut());
  }

  late final _$deleteAccountAsyncAction = AsyncAction(
    'AuthStoreBase.deleteAccount',
    context: context,
  );

  @override
  Future<void> deleteAccount() {
    return _$deleteAccountAsyncAction.run(() => super.deleteAccount());
  }

  late final _$clearLocalSessionAsyncAction = AsyncAction(
    'AuthStoreBase.clearLocalSession',
    context: context,
  );

  @override
  Future<void> clearLocalSession() {
    return _$clearLocalSessionAsyncAction.run(() => super.clearLocalSession());
  }

  @override
  String toString() {
    return '''
user: ${user},
signingIn: ${signingIn},
error: ${error},
isSignedIn: ${isSignedIn}
    ''';
  }
}
