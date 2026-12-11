// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$OnboardingStore on OnboardingStoreBase, Store {
  Computed<bool>? _$hasSelectionComputed;

  @override
  bool get hasSelection => (_$hasSelectionComputed ??= Computed<bool>(
    () => super.hasSelection,
    name: 'OnboardingStoreBase.hasSelection',
  )).value;

  late final _$selectedAtom = Atom(
    name: 'OnboardingStoreBase.selected',
    context: context,
  );

  @override
  ObservableList<String> get selected {
    _$selectedAtom.reportRead();
    return super.selected;
  }

  @override
  set selected(ObservableList<String> value) {
    _$selectedAtom.reportWrite(value, super.selected, () {
      super.selected = value;
    });
  }

  late final _$rememberAtom = Atom(
    name: 'OnboardingStoreBase.remember',
    context: context,
  );

  @override
  bool get remember {
    _$rememberAtom.reportRead();
    return super.remember;
  }

  @override
  set remember(bool value) {
    _$rememberAtom.reportWrite(value, super.remember, () {
      super.remember = value;
    });
  }

  late final _$interestsSavedAtom = Atom(
    name: 'OnboardingStoreBase.interestsSaved',
    context: context,
  );

  @override
  bool get interestsSaved {
    _$interestsSavedAtom.reportRead();
    return super.interestsSaved;
  }

  @override
  set interestsSaved(bool value) {
    _$interestsSavedAtom.reportWrite(value, super.interestsSaved, () {
      super.interestsSaved = value;
    });
  }

  late final _$savingAtom = Atom(
    name: 'OnboardingStoreBase.saving',
    context: context,
  );

  @override
  bool get saving {
    _$savingAtom.reportRead();
    return super.saving;
  }

  @override
  set saving(bool value) {
    _$savingAtom.reportWrite(value, super.saving, () {
      super.saving = value;
    });
  }

  late final _$errorAtom = Atom(
    name: 'OnboardingStoreBase.error',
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

  late final _$continueWithChoiceAsyncAction = AsyncAction(
    'OnboardingStoreBase.continueWithChoice',
    context: context,
  );

  @override
  Future<bool> continueWithChoice() {
    return _$continueWithChoiceAsyncAction.run(
      () => super.continueWithChoice(),
    );
  }

  late final _$OnboardingStoreBaseActionController = ActionController(
    name: 'OnboardingStoreBase',
    context: context,
  );

  @override
  void preselect(String? topic) {
    final _$actionInfo = _$OnboardingStoreBaseActionController.startAction(
      name: 'OnboardingStoreBase.preselect',
    );
    try {
      return super.preselect(topic);
    } finally {
      _$OnboardingStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  bool toggle(String topic) {
    final _$actionInfo = _$OnboardingStoreBaseActionController.startAction(
      name: 'OnboardingStoreBase.toggle',
    );
    try {
      return super.toggle(topic);
    } finally {
      _$OnboardingStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void skipInterests() {
    final _$actionInfo = _$OnboardingStoreBaseActionController.startAction(
      name: 'OnboardingStoreBase.skipInterests',
    );
    try {
      return super.skipInterests();
    } finally {
      _$OnboardingStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setRemember(bool value) {
    final _$actionInfo = _$OnboardingStoreBaseActionController.startAction(
      name: 'OnboardingStoreBase.setRemember',
    );
    try {
      return super.setRemember(value);
    } finally {
      _$OnboardingStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void continueWithoutSaving() {
    final _$actionInfo = _$OnboardingStoreBaseActionController.startAction(
      name: 'OnboardingStoreBase.continueWithoutSaving',
    );
    try {
      return super.continueWithoutSaving();
    } finally {
      _$OnboardingStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$OnboardingStoreBaseActionController.startAction(
      name: 'OnboardingStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$OnboardingStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
selected: ${selected},
remember: ${remember},
interestsSaved: ${interestsSaved},
saving: ${saving},
error: ${error},
hasSelection: ${hasSelection}
    ''';
  }
}
