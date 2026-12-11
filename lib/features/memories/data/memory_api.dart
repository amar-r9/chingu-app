import '../../../core/network/api_client.dart';
import 'memory_models.dart';

/// What Chingu remembers (FLUTTER_API.md section 5). Facts shared in chat are
/// saved by the server; [create] is for onboarding picks.
class MemoryApi {
  MemoryApi(this._client);

  final ApiClient _client;

  Future<List<Memory>> approved() async {
    final data = await _client.get('/chingu/memories');
    final list = data is List
        ? data
        : (data is Map ? data['content'] as List? : null) ?? [];
    return list
        .whereType<Map>()
        .map((m) => Memory.fromJson(m.cast<String, dynamic>()))
        .toList();
  }

  /// "Forget this", or Undo in the chat. Deleted for good.
  Future<void> forget(String id) => _client.delete('/chingu/memories/$id');

  Future<Memory?> edit(String id, String text) async {
    final data = await _client.patch(
      '/chingu/memories/$id',
      body: {'text': text},
    );
    return data is Map ? Memory.fromJson(data.cast<String, dynamic>()) : null;
  }

  /// 1-20 at a time. Repeats are skipped.
  Future<void> create(
    List<({String text, String? category})> items, {
    String source = 'USER',
  }) => _client.post(
    '/chingu/memories',
    body: {
      'memories': [
        for (final i in items)
          {
            'text': i.text,
            if (i.category != null) 'category': i.category,
            'source': source,
          },
      ],
    },
  );

  Future<void> forgetAll() => _client.delete('/chingu/memories');

  /// Deletes all chats and memories.
  Future<void> deleteAllData() => _client.delete('/chingu/me/data');
}
