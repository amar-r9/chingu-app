import '../../../core/network/api_client.dart';
import 'calendar_models.dart';

/// Undoing events Chingu added (FLUTTER_API.md section 6). Reading and adding
/// happen on the server, while Chingu answers a message.
class CalendarApi {
  CalendarApi(this._client);

  final ApiClient _client;

  /// Takes the event out of Google Calendar again.
  Future<CalendarEvent> undo(String eventId, String calendarToken) async {
    final data = await _client.post(
      '/chingu/calendar/events/$eventId/undo',
      body: {'calendarToken': calendarToken},
    );
    return CalendarEvent.fromJson((data as Map).cast<String, dynamic>());
  }
}
