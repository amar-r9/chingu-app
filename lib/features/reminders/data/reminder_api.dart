import '../../../core/network/api_client.dart';
import 'reminder_models.dart';

/// Reminders (FLUTTER_API.md). The server keeps the user's yes or no; the
/// phone does the reminding.
class ReminderApi {
  ReminderApi(this._client);

  final ApiClient _client;

  Future<Reminder> confirm(String id) async {
    final data = await _client.post('/chingu/reminders/$id/confirm');
    return Reminder.fromJson((data as Map).cast<String, dynamic>());
  }

  /// "Not now" on a proposal, or Cancel on a set reminder.
  Future<void> remove(String id) => _client.delete('/chingu/reminders/$id');

  /// Upcoming reminders the user set, to schedule again on a new install.
  Future<List<Reminder>> upcoming() async {
    final data = await _client.get(
      '/chingu/reminders',
      query: {'status': 'SET'},
    );
    final list = data is List
        ? data
        : (data is Map ? data['content'] as List? : null) ?? [];
    return list
        .whereType<Map>()
        .map((m) => Reminder.fromJson(m.cast<String, dynamic>()))
        .toList();
  }
}
