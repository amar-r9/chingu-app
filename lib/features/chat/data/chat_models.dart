import '../../calendar/data/calendar_models.dart';
import '../../memories/data/memory_models.dart';
import '../../picks/data/pick_models.dart';
import '../../reminders/data/reminder_models.dart';

class Conversation {
  Conversation({required this.id, this.title, this.updatedAt});

  final String id;
  final String? title;
  final DateTime? updatedAt;

  factory Conversation.fromJson(Map<String, dynamic> j) => Conversation(
    id: '${j['id']}',
    title: j['title'] as String?,
    updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? ''),
  );
}

/// A card under an assistant reply. Unknown types are kept but not shown.
class ChatCard {
  ChatCard({
    required this.type,
    this.memory,
    this.event,
    this.reminder,
    this.movies = const [],
    this.recipe,
  });

  final String type;
  final Memory? memory;
  final CalendarEvent? event;
  final Reminder? reminder;
  final List<Movie> movies;
  final Recipe? recipe;

  bool get isMovieOptions => type == 'movie_options' && movies.isNotEmpty;
  bool get isRecipe => type == 'recipe' && recipe != null;

  /// "Remind you?" or an already set reminder.
  bool get isReminder =>
      (type == 'reminder_proposal' || type == 'reminder_set') &&
      reminder != null;

  /// "Remember this?": nothing is saved until the user taps Yes.
  bool get isMemoryProposal => type == 'memory_proposal' && memory != null;

  /// Saved because the user asked in so many words ("remember that I...").
  bool get isRemembered => type == 'memory_saved' && memory != null;
  bool get isCalendarEvent => type == 'calendar_event' && event != null;

  /// "Add to your calendar?": nothing is added until the user taps Add.
  bool get isCalendarProposal => type == 'calendar_proposal' && event != null;

  factory ChatCard.fromJson(Map<String, dynamic> j) {
    final m = j['memory'];
    final e = j['event'];
    final r = j['reminder'];
    final rc = j['recipe'];
    return ChatCard(
      movies: ((j['movies'] as List?) ?? const [])
          .whereType<Map>()
          .map((m) => Movie.fromJson(m.cast()))
          .toList(),
      recipe: rc is Map ? Recipe.fromJson(rc.cast()) : null,
      reminder: r is Map ? Reminder.fromJson(r.cast()) : null,
      type: j['type'] as String? ?? 'unknown',
      memory: m is Map ? Memory.fromJson(m.cast<String, dynamic>()) : null,
      event: e is Map ? CalendarEvent.fromJson(e.cast()) : null,
    );
  }
}

/// Something real coming up, picked for the user.
class Suggestion {
  Suggestion({
    required this.kind,
    required this.title,
    required this.reason,
    required this.prompt,
    this.date,
    this.startsAt,
    this.url,
    this.source,
  });

  /// MOVIE, SHOW, SPORT, EVENT, BOOK or PLAYLIST.
  final String kind;
  final String title;
  final String reason;

  /// Sent as the user's message when they tap it.
  final String prompt;
  final DateTime? date;
  final DateTime? startsAt;
  final String? url;
  final String? source;

  factory Suggestion.fromJson(Map<String, dynamic> j) => Suggestion(
    kind: j['kind'] as String? ?? '',
    title: j['title'] as String? ?? '',
    reason: j['reason'] as String? ?? '',
    prompt: j['prompt'] as String? ?? 'Tell me more about ${j['title']}.',
    date: DateTime.tryParse(j['date'] as String? ?? ''),
    startsAt: DateTime.tryParse(j['startsAt'] as String? ?? ''),
    url: j['url'] as String?,
    source: j['source'] as String?,
  );
}

enum ChatRole { user, assistant }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.cards = const [],
    this.createdAt,
    this.failed = false,
    this.local = false,
  });

  final String id;
  final ChatRole role;
  final String content;
  final List<ChatCard> cards;
  final DateTime? createdAt;

  /// A user message that didn't reach Chingu; offer to resend.
  final bool failed;

  /// Shown only on this device (greetings, confirmations), never sent.
  final bool local;

  bool get isUser => role == ChatRole.user;

  ChatMessage copyWith({bool? failed}) => ChatMessage(
    id: id,
    role: role,
    content: content,
    cards: cards,
    createdAt: createdAt,
    failed: failed ?? this.failed,
    local: local,
  );

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: '${j['id']}',
    role: j['role'] == 'USER' ? ChatRole.user : ChatRole.assistant,
    content: j['content'] as String? ?? '',
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? ''),
    cards: ((j['cards'] as List?) ?? const [])
        .whereType<Map>()
        .map((c) => ChatCard.fromJson(c.cast<String, dynamic>()))
        .toList(),
  );
}
