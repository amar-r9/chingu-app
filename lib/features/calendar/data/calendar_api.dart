import '../../../core/network/api_client.dart';
import 'calendar_models.dart';

/// Calendar events (FLUTTER_API.md section 6). Chingu only proposes an event
/// while it answers; it's added when the user taps Add, and can be undone.
class CalendarApi {
  CalendarApi(this._client);

  final ApiClient _client;

  /// "Add to calendar" on a proposal. Returns the event as added.
  /// [token] is the Google token, or the Microsoft one for an Outlook event.
  Future<CalendarEvent> confirm(
    String proposalId,
    String token, {
    bool outlook = false,
  }) async {
    final data = await _client.post(
      '/chingu/calendar/proposals/$proposalId/confirm',
      body: {outlook ? 'outlookToken' : 'calendarToken': token},
    );
    return CalendarEvent.fromJson((data as Map).cast<String, dynamic>());
  }

  /// "Not now" on a proposal. Nothing is added.
  Future<void> decline(String proposalId) =>
      _client.delete('/chingu/calendar/proposals/$proposalId');

  /// Takes the event out of Google Calendar again.
  Future<CalendarEvent> undo(
    String eventId,
    String token, {
    bool outlook = false,
  }) async {
    final data = await _client.post(
      '/chingu/calendar/events/$eventId/undo',
      body: {outlook ? 'outlookToken' : 'calendarToken': token},
    );
    return CalendarEvent.fromJson((data as Map).cast<String, dynamic>());
  }
}
