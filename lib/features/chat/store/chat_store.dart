import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';
import 'package:uuid/uuid.dart';

import '../../../core/animation/chingu_animation.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/timezone.dart';
import '../../calendar/data/calendar_api.dart';
import '../../calendar/data/calendar_models.dart';
import '../../calendar/store/calendar_store.dart';
import '../../memories/data/memory_api.dart';
import '../../memories/data/memory_models.dart';
import '../../onboarding/store/onboarding_store.dart';
import '../../outlook/store/outlook_store.dart';
import '../../reminders/data/reminder_api.dart';
import '../../reminders/data/reminder_models.dart';
import '../../reminders/data/reminder_scheduler.dart';
import '../data/chat_api.dart';
import '../data/chat_models.dart';

part 'chat_store.g.dart';

/// State of a "Remember this?" card in the chat.
enum ProposalState { pending, saving, saved, dismissed, expired }

/// Screen 05 (chat home) and the live conversation: the memory consent flow
/// from screen 08 ("Remember this?" with Yes and No), and calendar events with
/// an undo.
class ChatStore = ChatStoreBase with _$ChatStore;

abstract class ChatStoreBase with Store {
  ChatStoreBase({
    required this.api,
    required this.memoryApi,
    required this.onboarding,
    required this.calendar,
    required this.calendarApi,
    required this.reminderApi,
    required this.reminders,
    required this.outlook,
  });

  final ChatApi api;
  final MemoryApi memoryApi;
  final OnboardingStore onboarding;
  final CalendarStore calendar;
  final CalendarApi calendarApi;
  final ReminderApi reminderApi;
  final ReminderScheduler reminders;
  final OutlookStore outlook;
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

  /// The header animation. One-shots return to [_rest] via [onAnimationDone].
  @observable
  ChinguAnimation character = ChinguAnimation.idleBlink;

  /// What the header goes back to after a one-shot: the scene for the idea
  /// on screen, or idle. Cleared when the user moves on.
  ChinguAnimation _rest = ChinguAnimation.idleBlink;

  @action
  void _settle(ChinguAnimation rest) {
    _rest = rest;
    if (character.loop) character = rest;
  }

  /// What Chingu is busy with: thinking, searching or calendar.
  @observable
  String activity = 'thinking';

  /// Upcoming things picked for the user. Shown until they send something.
  @observable
  ObservableList<Suggestion> suggestions = ObservableList<Suggestion>();

  /// "Remember this?" cards by memory id. Only Yes saves a memory.
  @observable
  ObservableMap<String, ProposalState> proposals =
      ObservableMap<String, ProposalState>();

  /// "Add to your calendar?" cards by proposal id. Only Add writes to the
  /// calendar.
  @observable
  ObservableMap<String, ProposalState> eventProposals =
      ObservableMap<String, ProposalState>();

  /// Events added from a proposal, by proposal id.
  @observable
  ObservableMap<String, CalendarEvent> added =
      ObservableMap<String, CalendarEvent>();

  /// Reminder cards by reminder id: pending until Set reminder, saved once
  /// set, dismissed once declined or cancelled.
  @observable
  ObservableMap<String, ProposalState> reminderStates =
      ObservableMap<String, ProposalState>();

  /// True when the last failure was 409 MEMORY_FULL.
  @observable
  bool memoryFull = false;

  /// Memories taken back with Undo, by id.
  @observable
  ObservableSet<String> forgotten = ObservableSet<String>();

  /// The newest state of calendar events touched here, by id.
  @observable
  ObservableMap<String, CalendarEvent> events =
      ObservableMap<String, CalendarEvent>();

  /// Events being taken out of the calendar.
  @observable
  ObservableSet<String> removing = ObservableSet<String>();

  /// A short, safe-to-show error for a banner/snackbar.
  @observable
  String? notice;

  @computed
  bool get isEmpty => messages.isEmpty && !streaming;

  @computed
  String get statusText {
    if (streaming && visibleReply.isEmpty) {
      return switch (activity) {
        'searching' => 'Looking it up…',
        'calendar' => 'Checking your calendar…',
        _ => 'Thinking…',
      };
    }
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
      unawaited(loadSuggestions());
      unawaited(_rescheduleReminders());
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

  /// Nice to have, so a failure shows nothing.
  Future<void> loadSuggestions() async {
    final before = messages.length;
    try {
      final found = await api.suggestions(timezone: await deviceTimezone());
      if (streaming || messages.length != before) return; // moved on
      runInAction(() {
        suggestions = ObservableList.of(found);
        if (found.isNotEmpty) {
          _settle(sceneForKind(found.first.kind) ?? ChinguAnimation.idleBlink);
        }
      });
    } catch (e) {
      debugPrint('[Chingu] no suggestions: $e');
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
    final temp = ChatMessage(
      id: 'local-${_uuid.v4()}',
      role: ChatRole.user,
      content: text,
      createdAt: DateTime.now().toUtc(),
    );
    runInAction(() {
      notice = null;
      memoryFull = false;
      suggestions.clear();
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
      activity = 'thinking';
      streamingCards.clear();
      _rest = ChinguAnimation.idleBlink; // the user moved on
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
        calendarToken: await calendar.token(),
        outlookToken: await outlook.token(),
        sessionInterests: onboarding.sessionInterests,
      )) {
        switch (e.name) {
          case 'state':
            // "Let me check" was not the answer: start over with the bubble.
            _stopTyper();
            _buffer = '';
            runInAction(() {
              activity = e.data['state'] as String? ?? 'thinking';
              visibleReply = '';
              character = ChinguAnimation.thinking;
            });
          case 'delta':
            _buffer += e.data['text'] as String? ?? '';
            if (character == ChinguAnimation.thinking) {
              runInAction(
                () => character =
                    sceneFor(temp.content) ?? ChinguAnimation.idleBlink,
              );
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
      _rest = msg.cards.any((c) => c.isCalendarProposal)
          ? ChinguAnimation.planningAMeetup
          : msg.cards.any((c) => c.isRecipe)
          ? ChinguAnimation.cookingWithMusic
          : msg.cards.any((c) => c.isMovieOptions)
          ? ChinguAnimation.movieNight
          : sceneFor(temp.content, msg.content) ?? ChinguAnimation.idleBlink;
      character = _rest;
      if (msg.cards.any((c) => c.isMemoryProposal)) {
        character = ChinguAnimation.preferenceAcknowledged;
      } else if (msg.cards.any((c) => c.isRemembered)) {
        character = ChinguAnimation.memorySaved;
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
    _rest = ChinguAnimation.idleBlink;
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
        if (c.isReminder) {
          reminderStates.putIfAbsent(
            c.reminder!.id,
            () =>
                c.reminder!.isSet ? ProposalState.saved : ProposalState.pending,
          );
          continue;
        }
        if (c.isCalendarProposal) {
          eventProposals.putIfAbsent(c.event!.id, () => ProposalState.pending);
          continue;
        }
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

  /// "Yes, remember" on a "Remember this?" card. Only this button saves a
  /// memory from the chat.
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

  /// "No thanks" on a "Remember this?" card: the question is deleted for good.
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

  /// "Add to calendar" on a proposal. Asks for calendar access first if it
  /// isn't connected yet.
  Future<void> confirmEvent(CalendarEvent proposal) async {
    if (eventProposals[proposal.id] != ProposalState.pending) return;
    runInAction(() => eventProposals[proposal.id] = ProposalState.saving);
    try {
      final ms = proposal.isOutlook;
      var token = ms ? await outlook.token() : await calendar.token();
      final connected = ms ? outlook.connected : calendar.connected;
      if (token == null &&
          !connected &&
          await (ms ? outlook.connect() : calendar.connect())) {
        runInAction(() => character = ChinguAnimation.permissionConnected);
        token = ms ? await outlook.token() : await calendar.token();
      }
      if (token == null) {
        runInAction(() {
          eventProposals[proposal.id] = ProposalState.pending;
          notice =
              (ms ? outlook.error : calendar.error) ??
              'Connect your ${ms ? 'Outlook calendar' : 'Google Calendar'} first, then tap Add again.';
        });
        return;
      }
      final event = await calendarApi.confirm(proposal.id, token, outlook: ms);
      runInAction(() {
        added[proposal.id] = event;
        eventProposals[proposal.id] = ProposalState.saved;
      });
    } on ApiException catch (e) {
      runInAction(() {
        switch (e.status) {
          case 410:
            eventProposals[proposal.id] = ProposalState.expired;
          case 404:
            eventProposals[proposal.id] = ProposalState.dismissed;
          default:
            eventProposals[proposal.id] = ProposalState.pending;
            notice = e.message;
        }
      });
    }
  }

  /// Set reminders live on the phone; schedule them again in case this is a
  /// new install. Quiet on failure.
  Future<void> _rescheduleReminders() async {
    try {
      for (final r in await reminderApi.upcoming()) {
        await reminders.schedule(r);
      }
    } catch (e) {
      debugPrint('[Chingu] reminders not rescheduled: $e');
    }
  }

  /// "Set reminder": asks for notifications first, then records the yes and
  /// schedules it on this phone.
  Future<void> setReminder(Reminder r) async {
    if (reminderStates[r.id] != ProposalState.pending) return;
    runInAction(() => reminderStates[r.id] = ProposalState.saving);
    if (!await reminders.allow()) {
      runInAction(() {
        reminderStates[r.id] = ProposalState.pending;
        notice =
            'Turn on notifications for Chingu in your phone’s settings, then tap Set reminder again.';
      });
      return;
    }
    try {
      final set = await reminderApi.confirm(r.id);
      await reminders.schedule(set);
      runInAction(() => reminderStates[r.id] = ProposalState.saved);
    } on ApiException catch (e) {
      runInAction(() {
        switch (e.status) {
          case 410:
            reminderStates[r.id] = ProposalState.expired;
          case 404:
            reminderStates[r.id] = ProposalState.dismissed;
          default:
            reminderStates[r.id] = ProposalState.pending;
            notice = e.message;
        }
      });
    }
  }

  /// "Not now" on a proposal, or Cancel on a set reminder.
  Future<void> dropReminder(Reminder r) async {
    final before = reminderStates[r.id];
    if (before != ProposalState.pending && before != ProposalState.saved) {
      return;
    }
    runInAction(() => reminderStates[r.id] = ProposalState.saving);
    try {
      await reminderApi.remove(r.id);
    } on ApiException catch (e) {
      if (e.status != 404 && e.status != 410) {
        runInAction(() {
          reminderStates[r.id] = before!;
          notice = e.message;
        });
        return;
      }
    }
    await reminders.cancel(r.id);
    runInAction(() => reminderStates[r.id] = ProposalState.dismissed);
  }

  /// "Not now" on a proposal: nothing is added.
  Future<void> declineEvent(CalendarEvent proposal) async {
    if (eventProposals[proposal.id] != ProposalState.pending) return;
    runInAction(() => eventProposals[proposal.id] = ProposalState.saving);
    try {
      await calendarApi.decline(proposal.id);
      runInAction(() => eventProposals[proposal.id] = ProposalState.dismissed);
    } on ApiException catch (e) {
      runInAction(() {
        if (e.status == 404 || e.status == 410) {
          eventProposals[proposal.id] = ProposalState.dismissed;
        } else {
          eventProposals[proposal.id] = ProposalState.pending;
          notice = e.message;
        }
      });
    }
  }

  /// Undo on a "Remembered" card: the memory is deleted for good.
  Future<void> undoMemory(Memory memory) async {
    if (forgotten.contains(memory.id)) return;
    runInAction(() => forgotten.add(memory.id));
    try {
      await memoryApi.forget(memory.id);
    } on ApiException catch (e) {
      if (e.status == 404) return; // already gone
      runInAction(() {
        forgotten.remove(memory.id);
        notice = e.message;
      });
    }
  }

  /// Undo on a calendar card: the event leaves the calendar again.
  Future<void> undoEvent(CalendarEvent event) async {
    if (removing.contains(event.id)) return;
    runInAction(() => removing.add(event.id));
    try {
      final ms = event.isOutlook;
      final token = ms ? await outlook.token() : await calendar.token();
      if (token == null) {
        runInAction(
          () => notice =
              'Your calendar isn’t connected, so I can’t remove it from here. You can delete it in ${ms ? 'Outlook' : 'Google Calendar'}.',
        );
        return;
      }
      final updated = await calendarApi.undo(event.id, token, outlook: ms);
      runInAction(() => events[event.id] = updated);
    } on ApiException catch (e) {
      runInAction(() => notice = e.message);
    } finally {
      runInAction(() => removing.remove(event.id));
    }
  }

  @action
  void onAnimationDone() {
    if (!character.loop) character = _rest;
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
    eventProposals.clear();
    added.clear();
    reminderStates.clear();
    notice = null;
    _rest = suggestions.isEmpty
        ? ChinguAnimation.idleBlink
        : sceneForKind(suggestions.first.kind) ?? ChinguAnimation.idleBlink;
    character = _rest;
    if (suggestions.isEmpty) unawaited(loadSuggestions());
  }

  @action
  void reset() {
    _stopTyper();
    conversationId = null;
    messages.clear();
    suggestions.clear();
    proposals.clear();
    eventProposals.clear();
    added.clear();
    reminderStates.clear();
    memoryFull = false;
    forgotten.clear();
    events.clear();
    removing.clear();
    initialized = false;
    loading = false;
    loadError = null;
    streaming = false;
    visibleReply = '';
    notice = null;
    _rest = ChinguAnimation.idleBlink;
    character = ChinguAnimation.idleBlink;
    _queued = null;
  }
}
