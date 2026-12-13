// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ChatStore on ChatStoreBase, Store {
  Computed<bool>? _$isEmptyComputed;

  @override
  bool get isEmpty => (_$isEmptyComputed ??= Computed<bool>(
    () => super.isEmpty,
    name: 'ChatStoreBase.isEmpty',
  )).value;
  Computed<String>? _$statusTextComputed;

  @override
  String get statusText => (_$statusTextComputed ??= Computed<String>(
    () => super.statusText,
    name: 'ChatStoreBase.statusText',
  )).value;

  late final _$conversationIdAtom = Atom(
    name: 'ChatStoreBase.conversationId',
    context: context,
  );

  @override
  String? get conversationId {
    _$conversationIdAtom.reportRead();
    return super.conversationId;
  }

  @override
  set conversationId(String? value) {
    _$conversationIdAtom.reportWrite(value, super.conversationId, () {
      super.conversationId = value;
    });
  }

  late final _$messagesAtom = Atom(
    name: 'ChatStoreBase.messages',
    context: context,
  );

  @override
  ObservableList<ChatMessage> get messages {
    _$messagesAtom.reportRead();
    return super.messages;
  }

  @override
  set messages(ObservableList<ChatMessage> value) {
    _$messagesAtom.reportWrite(value, super.messages, () {
      super.messages = value;
    });
  }

  late final _$loadingAtom = Atom(
    name: 'ChatStoreBase.loading',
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

  late final _$initializedAtom = Atom(
    name: 'ChatStoreBase.initialized',
    context: context,
  );

  @override
  bool get initialized {
    _$initializedAtom.reportRead();
    return super.initialized;
  }

  @override
  set initialized(bool value) {
    _$initializedAtom.reportWrite(value, super.initialized, () {
      super.initialized = value;
    });
  }

  late final _$loadErrorAtom = Atom(
    name: 'ChatStoreBase.loadError',
    context: context,
  );

  @override
  String? get loadError {
    _$loadErrorAtom.reportRead();
    return super.loadError;
  }

  @override
  set loadError(String? value) {
    _$loadErrorAtom.reportWrite(value, super.loadError, () {
      super.loadError = value;
    });
  }

  late final _$streamingAtom = Atom(
    name: 'ChatStoreBase.streaming',
    context: context,
  );

  @override
  bool get streaming {
    _$streamingAtom.reportRead();
    return super.streaming;
  }

  @override
  set streaming(bool value) {
    _$streamingAtom.reportWrite(value, super.streaming, () {
      super.streaming = value;
    });
  }

  late final _$visibleReplyAtom = Atom(
    name: 'ChatStoreBase.visibleReply',
    context: context,
  );

  @override
  String get visibleReply {
    _$visibleReplyAtom.reportRead();
    return super.visibleReply;
  }

  @override
  set visibleReply(String value) {
    _$visibleReplyAtom.reportWrite(value, super.visibleReply, () {
      super.visibleReply = value;
    });
  }

  late final _$streamingCardsAtom = Atom(
    name: 'ChatStoreBase.streamingCards',
    context: context,
  );

  @override
  ObservableList<ChatCard> get streamingCards {
    _$streamingCardsAtom.reportRead();
    return super.streamingCards;
  }

  @override
  set streamingCards(ObservableList<ChatCard> value) {
    _$streamingCardsAtom.reportWrite(value, super.streamingCards, () {
      super.streamingCards = value;
    });
  }

  late final _$characterAtom = Atom(
    name: 'ChatStoreBase.character',
    context: context,
  );

  @override
  ChinguAnimation get character {
    _$characterAtom.reportRead();
    return super.character;
  }

  @override
  set character(ChinguAnimation value) {
    _$characterAtom.reportWrite(value, super.character, () {
      super.character = value;
    });
  }

  late final _$activityAtom = Atom(
    name: 'ChatStoreBase.activity',
    context: context,
  );

  @override
  String get activity {
    _$activityAtom.reportRead();
    return super.activity;
  }

  @override
  set activity(String value) {
    _$activityAtom.reportWrite(value, super.activity, () {
      super.activity = value;
    });
  }

  late final _$suggestionsAtom = Atom(
    name: 'ChatStoreBase.suggestions',
    context: context,
  );

  @override
  ObservableList<Suggestion> get suggestions {
    _$suggestionsAtom.reportRead();
    return super.suggestions;
  }

  @override
  set suggestions(ObservableList<Suggestion> value) {
    _$suggestionsAtom.reportWrite(value, super.suggestions, () {
      super.suggestions = value;
    });
  }

  late final _$proposalsAtom = Atom(
    name: 'ChatStoreBase.proposals',
    context: context,
  );

  @override
  ObservableMap<String, ProposalState> get proposals {
    _$proposalsAtom.reportRead();
    return super.proposals;
  }

  @override
  set proposals(ObservableMap<String, ProposalState> value) {
    _$proposalsAtom.reportWrite(value, super.proposals, () {
      super.proposals = value;
    });
  }

  late final _$eventProposalsAtom = Atom(
    name: 'ChatStoreBase.eventProposals',
    context: context,
  );

  @override
  ObservableMap<String, ProposalState> get eventProposals {
    _$eventProposalsAtom.reportRead();
    return super.eventProposals;
  }

  @override
  set eventProposals(ObservableMap<String, ProposalState> value) {
    _$eventProposalsAtom.reportWrite(value, super.eventProposals, () {
      super.eventProposals = value;
    });
  }

  late final _$addedAtom = Atom(name: 'ChatStoreBase.added', context: context);

  @override
  ObservableMap<String, CalendarEvent> get added {
    _$addedAtom.reportRead();
    return super.added;
  }

  @override
  set added(ObservableMap<String, CalendarEvent> value) {
    _$addedAtom.reportWrite(value, super.added, () {
      super.added = value;
    });
  }

  late final _$reminderStatesAtom = Atom(
    name: 'ChatStoreBase.reminderStates',
    context: context,
  );

  @override
  ObservableMap<String, ProposalState> get reminderStates {
    _$reminderStatesAtom.reportRead();
    return super.reminderStates;
  }

  @override
  set reminderStates(ObservableMap<String, ProposalState> value) {
    _$reminderStatesAtom.reportWrite(value, super.reminderStates, () {
      super.reminderStates = value;
    });
  }

  late final _$memoryFullAtom = Atom(
    name: 'ChatStoreBase.memoryFull',
    context: context,
  );

  @override
  bool get memoryFull {
    _$memoryFullAtom.reportRead();
    return super.memoryFull;
  }

  @override
  set memoryFull(bool value) {
    _$memoryFullAtom.reportWrite(value, super.memoryFull, () {
      super.memoryFull = value;
    });
  }

  late final _$forgottenAtom = Atom(
    name: 'ChatStoreBase.forgotten',
    context: context,
  );

  @override
  ObservableSet<String> get forgotten {
    _$forgottenAtom.reportRead();
    return super.forgotten;
  }

  @override
  set forgotten(ObservableSet<String> value) {
    _$forgottenAtom.reportWrite(value, super.forgotten, () {
      super.forgotten = value;
    });
  }

  late final _$eventsAtom = Atom(
    name: 'ChatStoreBase.events',
    context: context,
  );

  @override
  ObservableMap<String, CalendarEvent> get events {
    _$eventsAtom.reportRead();
    return super.events;
  }

  @override
  set events(ObservableMap<String, CalendarEvent> value) {
    _$eventsAtom.reportWrite(value, super.events, () {
      super.events = value;
    });
  }

  late final _$removingAtom = Atom(
    name: 'ChatStoreBase.removing',
    context: context,
  );

  @override
  ObservableSet<String> get removing {
    _$removingAtom.reportRead();
    return super.removing;
  }

  @override
  set removing(ObservableSet<String> value) {
    _$removingAtom.reportWrite(value, super.removing, () {
      super.removing = value;
    });
  }

  late final _$noticeAtom = Atom(
    name: 'ChatStoreBase.notice',
    context: context,
  );

  @override
  String? get notice {
    _$noticeAtom.reportRead();
    return super.notice;
  }

  @override
  set notice(String? value) {
    _$noticeAtom.reportWrite(value, super.notice, () {
      super.notice = value;
    });
  }

  late final _$ChatStoreBaseActionController = ActionController(
    name: 'ChatStoreBase',
    context: context,
  );

  @override
  void _settle(ChinguAnimation rest) {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase._settle',
    );
    try {
      return super._settle(rest);
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _applyDone(ChatMessage temp, Map<String, dynamic> data) {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase._applyDone',
    );
    try {
      return super._applyDone(temp, data);
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _fail(ChatMessage temp, String message) {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase._fail',
    );
    try {
      return super._fail(temp, message);
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void onAnimationDone() {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase.onAnimationDone',
    );
    try {
      return super.onAnimationDone();
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearNotice() {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase.clearNotice',
    );
    try {
      return super.clearNotice();
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void newChat() {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase.newChat',
    );
    try {
      return super.newChat();
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$ChatStoreBaseActionController.startAction(
      name: 'ChatStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$ChatStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
conversationId: ${conversationId},
messages: ${messages},
loading: ${loading},
initialized: ${initialized},
loadError: ${loadError},
streaming: ${streaming},
visibleReply: ${visibleReply},
streamingCards: ${streamingCards},
character: ${character},
activity: ${activity},
suggestions: ${suggestions},
proposals: ${proposals},
eventProposals: ${eventProposals},
added: ${added},
reminderStates: ${reminderStates},
memoryFull: ${memoryFull},
forgotten: ${forgotten},
events: ${events},
removing: ${removing},
notice: ${notice},
isEmpty: ${isEmpty},
statusText: ${statusText}
    ''';
  }
}
