import '../../../core/network/api_client.dart';
import 'memory_models.dart';

/// Memories the user agrees to (FLUTTER_API.md section 5). Never call
/// [approve] or [create] unless the user just tapped for it.
class MemoryApi {
  MemoryApi(this._client);

  final ApiClient _client;

  Future<List<Memory>> approved() => _list(null);
  Future<List<Memory>> pending() => _list('PENDING');

  Future<List<Memory>> _list(String? status) async {
    final data = await _client.get(
      '/chingu/memories',
      query: status == null ? null : {'status': status},
    );
    final list = data is List
        ? data
        : (data is Map ? data['content'] as List? : null) ?? [];
    return list
        .whereType<Map>()
        .map((m) => Memory.fromJson(m.cast<String, dynamic>()))
        .toList();
  }

  /// "Yes, remember" on a "Remember this?" card. The only way a chat fact is
  /// saved.
  Future<Memory?> approve(String id) async {
    final data = await _client.post('/chingu/memories/$id/approve');
    return data is Map ? Memory.fromJson(data.cast<String, dynamic>()) : null;
  }

  /// "No thanks" on a "Remember this?" card, "Forget this", or Undo. Deleted
  /// for good.
  Future<void> forget(String id) => _client.delete('/chingu/memories/$id');

  Future<Memory?> edit(String id, String text) async {
    final data = await _client.patch(
      '/chingu/memories/$id',
      body: {'text': text},
    );
    return data is Map ? Memory.fromJson(data.cast<String, dynamic>()) : null;
  }

  /// Memories the user chose themselves (1-20). Repeats are skipped.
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

  /// Whether memory is paused: Chingu neither asks to remember nor uses what
  /// it remembers. Saved memories stay.
  Future<bool> paused() async {
    final data = await _client.get('/chingu/me/memory-settings');
    return data is Map && data['paused'] == true;
  }

  Future<bool> setPaused(bool paused) async {
    final data = await _client.put(
      '/chingu/me/memory-settings',
      body: {'paused': paused},
    );
    return data is Map ? data['paused'] == true : paused;
  }

  Future<void> forgetAll() => _client.delete('/chingu/memories');

  /// Deletes all chats and memories.
  Future<void> deleteAllData() => _client.delete('/chingu/me/data');
}
