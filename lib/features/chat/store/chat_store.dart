import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';
import 'package:uuid/uuid.dart';

import '../../../core/animation/chingu_animation.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/timezone.dart';
import '../../memories/data/memory_api.dart';
import '../../memories/data/memory_models.dart';
import '../../onboarding/store/onboarding_store.dart';
import '../data/chat_api.dart';
import '../data/chat_models.dart';

part 'chat_store.g.dart';

/// State of a memory question card in the chat.
enum ProposalState { pending, saving, saved, dismissed, expired }

/// Screen 05 (chat home) and the live conversation, including the memory
/// consent flow from screen 08.
class ChatStore = ChatStoreBase with _$ChatStore;

abstract class ChatStoreBase with Store {
  ChatStoreBase({
    required this.api,
    required this.memoryApi,
    required this.onboarding,
  });

  final ChatApi api;
  final MemoryApi memoryApi;
  final OnboardingStore onboarding;
  final _uuid = const Uuid();

  @observable
  String? conversationId;

  @observable
  ObservableList<ChatMessage> messages = ObservableList<ChatMessage>();

  @observable
  bool loading = false;

  @observable
  bool initialized = false;

  @observable
  String? loadError;

  /// A reply is being prepared or typed out.
  @observable
  bool streaming = false;

  /// The part of the streamed reply already revealed by the typing effect.
  @observable
  String visibleReply = '';

  @observable
  ObservableList<ChatCard> streamingCards = ObservableList<ChatCard>();

  /// The header animation. One-shots return to idle via [onAnimationDone].
  @observable
  ChinguAnimation character = ChinguAnimation.idleBlink;

  @observable
  ObservableMap<String, ProposalState> proposals =
      ObservableMap<String, ProposalState>();

  /// A short, safe-to-show error for a banner/snackbar.
  @observable
  String? notice;

  /// True when the last failure was 409 MEMORY_FULL.
  @observable
  bool memoryFull = false;

  @computed
  bool get isEmpty => messages.isEmpty && !streaming;

  @computed
  String get statusText {
    if (streaming && visibleReply.isEmpty) return 'Thinking…';
    if (character == ChinguAnimation.memorySaved) return 'Saved';
    return 'Here with you';
  }

  String _buffer = '';
  Timer? _typer;
  Completer<void>? _typedOut;
  String? _queued;

  /// Loads the latest conversation once per session.
  Future<void> init() async {
    if (initialized || loading) return;
    runInAction(() {
      loading = true;
      loadError = null;
    });
    try {
      final convs = await api.list(size: 1);
      if (convs.isNotEmpty) {
        final id = convs.first.id;
        final list = await api.messages(id);
        runInAction(() {
          conversationId = id;
          messages = ObservableList.of(list);
          _syncProposals(list);
        });
      }
      runInAction(() => initialized = true);
    } on ApiException catch (e) {
      runInAction(() => loadError = e.message);
    } finally {
      runInAction(() => loading = false);
    }
    final q = _queued;
    if (q != null && initialized) {
      _queued = null;
      await send(q);
    }
  }

  /// Sends [text] once the chat has loaded (used by onboarding screens).
  void queue(String text) {
    if (initialized) {
      send(text);
    } else {
      _queued = text;
    }
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || streaming) return;
    if (text.length > 2000) {
      notice =
          'That message is a bit long. Please keep it under 2,000 characters.';
      return;
    }
    notice = null;
    memoryFull = false;
    final temp = ChatMessage(
      id: 'local-${_uuid.v4()}',
      role: ChatRole.user,
      content: text,
      createdAt: DateTime.now().toUtc(),
    );
    runInAction(() {
      notice = null;
      memoryFull = false;
      messages.add(temp);
    });
    await _stream(temp);
  }

  Future<void> retry(ChatMessage failed) async {
    if (streaming) return;
    runInAction(() => messages.removeWhere((m) => m.id == failed.id));
    await send(failed.content);
  }

  Future<void> _stream(ChatMessage temp) async {
    runInAction(() {
      streaming = true;
      visibleReply = '';
      streamingCards.clear();
      character = ChinguAnimation.thinking;
    });
    _buffer = '';
    var gotDone = false;

    try {
      final id = conversationId ?? (await api.create()).id;
      runInAction(() => conversationId = id);
      final tz = await deviceTimezone();

      await for (final e in api.sendStream(
        id,
        content: temp.content,
        timezone: tz,
        sessionInterests: onboarding.sessionInterests,
      )) {
        switch (e.name) {
          case 'state':
            break;
          case 'delta':
            _buffer += e.data['text'] as String? ?? '';
            if (character == ChinguAnimation.thinking) {
              runInAction(() => character = ChinguAnimation.idleBlink);
            }
            _startTyper();
          case 'card':
            final card = ChatCard.fromJson(e.data);
            runInAction(() => streamingCards.add(card));
          case 'done':
            gotDone = true;
            await _finishTyping();
            _applyDone(temp, e.data);
          case 'error':
            final err = ApiException.fromBody(200, e.data);
            _fail(temp, err.message);
            return;
        }
        if (gotDone) break;
      }
      if (!gotDone) await _recoverAfterDrop(temp);
    } on ApiException catch (e) {
      if (e.code == 'MEMORY_FULL') runInAction(() => memoryFull = true);
      _fail(temp, e.message);
    } catch (e) {
      debugPrint('[Chingu] stream dropped: $e');
      await _recoverAfterDrop(temp);
    } finally {
      _stopTyper();
      runInAction(() {
        streaming = false;
        visibleReply = '';
        streamingCards.clear();
        if (character == ChinguAnimation.thinking) {
          character = ChinguAnimation.idleBlink;
        }
      });
    }
  }

  @action
  void _applyDone(ChatMessage temp, Map<String, dynamic> data) {
    final user = data['userMessage'];
    final reply = data['reply'];
    final i = messages.indexWhere((m) => m.id == temp.id);
    if (user is Map && i >= 0) {
      messages[i] = ChatMessage.fromJson(user.cast<String, dynamic>());
    }
    if (reply is Map) {
      final msg = ChatMessage.fromJson(reply.cast<String, dynamic>());
      messages.add(msg);
      _syncProposals([msg]);
      if (msg.cards.any((c) => c.isMemoryProposal)) {
        character = ChinguAnimation.preferenceAcknowledged;
      }
    }
  }

  /// The connection dropped before `done`: the reply is usually saved anyway,
  /// so reload before offering to resend.
  Future<void> _recoverAfterDrop(ChatMessage temp) async {
    final id = conversationId;
    if (id == null) return _fail(temp, "Can't reach Chingu right now.");
    try {
      final list = await api.messages(id);
      final hasIt =
          list.any((m) => m.isUser && m.content == temp.content) &&
          list.isNotEmpty &&
          !list.last.isUser;
      if (hasIt) {
        runInAction(() {
          messages = ObservableList.of(list);
          _syncProposals(list);
        });
        return;
      }
    } catch (_) {}
    _fail(temp, "That didn't go through. Tap to send it again.");
  }

  @action
  void _fail(ChatMessage temp, String message) {
    final i = messages.indexWhere((m) => m.id == temp.id);
    if (i >= 0) messages[i] = temp.copyWith(failed: true);
    notice = message;
    character = ChinguAnimation.idleBlink;
  }

  // Typing effect: reveal the streamed text at a steady pace, whatever size
  // the pieces arrive in.
  void _startTyper() {
    _typer ??= Timer.periodic(const Duration(milliseconds: 24), (_) {
      final remaining = _buffer.length - visibleReply.length;
      if (remaining <= 0) {
        _typedOut?.complete();
        _typedOut = null;
        return;
      }
      final step = remaining > 120 ? 8 : (remaining > 40 ? 4 : 2);
      final next = _buffer.substring(
        0,
        visibleReply.length + step.clamp(1, remaining),
      );
      runInAction(() => visibleReply = next);
    });
  }

  Future<void> _finishTyping() async {
    if (visibleReply.length >= _buffer.length) return;
    _startTyper();
    _typedOut ??= Completer<void>();
    await _typedOut!.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {},
    );
  }

  void _stopTyper() {
    _typer?.cancel();
    _typer = null;
    _typedOut = null;
  }

  void _syncProposals(List<ChatMessage> list) {
    for (final m in list) {
      for (final c in m.cards) {
        if (!c.isMemoryProposal) continue;
        final mem = c.memory!;
        final expired =
            mem.expiresAt != null && mem.expiresAt!.isBefore(DateTime.now());
        proposals[mem.id] = switch (mem.status) {
          MemoryStatus.approved => ProposalState.saved,
          MemoryStatus.pending =>
            expired ? ProposalState.expired : ProposalState.pending,
          MemoryStatus.unknown => ProposalState.dismissed,
        };
      }
    }
  }

  /// "Yes" on a memory question. Only this button saves a memory.
  Future<void> approve(Memory memory) async {
    if (proposals[memory.id] != ProposalState.pending) return;
    runInAction(() => proposals[memory.id] = ProposalState.saving);
    try {
      await memoryApi.approve(memory.id);
      runInAction(() {
        proposals[memory.id] = ProposalState.saved;
        character = ChinguAnimation.memorySaved;
        messages.add(
          ChatMessage(
            id: 'local-${_uuid.v4()}',
            role: ChatRole.user,
            content: 'Yes, remember that.',
            local: true,
          ),
        );
        messages.add(
          ChatMessage(
            id: 'local-${_uuid.v4()}',
            role: ChatRole.assistant,
            content:
                "Got it. I'll remember that for next time. You can edit or forget it anytime.",
            local: true,
          ),
        );
      });
    } on ApiException catch (e) {
      runInAction(() {
        switch (e.code) {
          case 'MEMORY_EXPIRED':
            proposals[memory.id] = ProposalState.expired;
          case 'RESOURCE_NOT_FOUND':
            proposals[memory.id] = ProposalState.dismissed;
          case 'MEMORY_FULL':
            proposals[memory.id] = ProposalState.pending;
            memoryFull = true;
            notice = e.message;
          default:
            proposals[memory.id] = ProposalState.pending;
            notice = e.message;
        }
      });
    }
  }

  /// "No" on a memory question: the proposal is deleted for good.
  Future<void> decline(Memory memory) async {
    if (proposals[memory.id] != ProposalState.pending) return;
    runInAction(() => proposals[memory.id] = ProposalState.saving);
    try {
      await memoryApi.forget(memory.id);
      runInAction(() => proposals[memory.id] = ProposalState.dismissed);
    } on ApiException catch (e) {
      runInAction(() {
        if (e.status == 404 || e.status == 410) {
          proposals[memory.id] = ProposalState.dismissed;
        } else {
          proposals[memory.id] = ProposalState.pending;
          notice = e.message;
        }
      });
    }
  }

  @action
  void onAnimationDone() {
    if (!character.loop) character = ChinguAnimation.idleBlink;
  }

  @action
  void clearNotice() {
    notice = null;
    memoryFull = false;
  }

  /// Starts a fresh conversation (the old one stays on the server).
  @action
  void newChat() {
    if (streaming) return;
    conversationId = null;
    messages.clear();
    proposals.clear();
    notice = null;
  }

  @action
  void reset() {
    _stopTyper();
    conversationId = null;
    messages.clear();
    proposals.clear();
    initialized = false;
    loading = false;
    loadError = null;
    streaming = false;
    visibleReply = '';
    notice = null;
    character = ChinguAnimation.idleBlink;
    _queued = null;
  }
}
