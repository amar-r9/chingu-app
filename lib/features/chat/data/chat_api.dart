import '../../../core/network/api_client.dart';
import '../../../core/network/sse.dart';
import 'chat_models.dart';

/// Conversations and streamed replies (FLUTTER_API.md section 4).
class ChatApi {
  ChatApi(this._client);

  final ApiClient _client;

  Future<Conversation> create() async => Conversation.fromJson(
    ((await _client.post('/chingu/conversations')) as Map).cast(),
  );

  Future<List<Conversation>> list({int page = 0, int size = 20}) async {
    final data = await _client.get(
      '/chingu/conversations',
      query: {'page': page, 'size': size},
    );
    return _content(data).map((m) => Conversation.fromJson(m)).toList();
  }

  Future<void> delete(String id) => _client.delete('/chingu/conversations/$id');

  /// Returns messages oldest first (the API sends newest first).
  Future<List<ChatMessage>> messages(
    String conversationId, {
    int page = 0,
    int size = 50,
  }) async {
    final data = await _client.get(
      '/chingu/conversations/$conversationId/messages',
      query: {'page': page, 'size': size},
    );
    return _content(
      data,
    ).map((m) => ChatMessage.fromJson(m)).toList().reversed.toList();
  }

  Stream<ChinguEvent> sendStream(
    String conversationId, {
    required String content,
    String? timezone,
    String? calendarToken,
    String? outlookToken,
    List<String> sessionInterests = const [],
  }) => _client.postStream(
    '/chingu/conversations/$conversationId/messages/stream',
    body: {
      'content': content,
      'timezone': ?timezone,
      'calendarToken': ?calendarToken,
      'outlookToken': ?outlookToken,
      if (sessionInterests.isNotEmpty)
        'sessionInterests': sessionInterests.take(12).toList(),
    },
  );

  /// Upcoming things that fit the user. Can take a while the first time each
  /// day; empty until Chingu knows something about them.
  Future<List<Suggestion>> suggestions({String? timezone}) async {
    final data = await _client.get(
      '/chingu/suggestions',
      query: {'timezone': ?timezone},
    );
    return _content(data).map(Suggestion.fromJson).toList();
  }

  List<Map<String, dynamic>> _content(Object? data) {
    final list = data is Map
        ? data['content'] as List?
        : (data is List ? data : null);
    return (list ?? const [])
        .whereType<Map>()
        .map((m) => m.cast<String, dynamic>())
        .toList();
  }
}
