import '../../memories/data/memory_models.dart';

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
  ChatCard({required this.type, this.memory, this.raw = const {}});

  final String type;
  final Memory? memory;
  final Map<String, dynamic> raw;

  bool get isMemoryProposal => type == 'memory_proposal' && memory != null;

  factory ChatCard.fromJson(Map<String, dynamic> j) {
    final m = j['memory'];
    return ChatCard(
      type: j['type'] as String? ?? 'unknown',
      memory: m is Map ? Memory.fromJson(m.cast<String, dynamic>()) : null,
      raw: j,
    );
  }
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
