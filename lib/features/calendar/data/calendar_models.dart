import 'package:intl/intl.dart';

/// An event in the user's Google Calendar, or one Chingu proposes to add
/// ([status] PENDING) that isn't written until the user confirms.
class CalendarEvent {
  CalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.location,
    this.link,
    this.removed = false,
    this.status,
    this.provider,
  });

  final String id;
  final String title;

  /// Local time ("2026-12-18T19:00"), or a date for an all-day event.
  final String start;
  final String end;
  final String? location;
  final String? link;
  final bool removed;

  /// Only on a proposal: PENDING until confirmed.
  final String? status;

  /// GOOGLE or OUTLOOK (null means Google, from before Outlook).
  final String? provider;

  bool get isOutlook => provider == 'OUTLOOK';

  bool get allDay => start.length == 10;

  /// "Fri 18 Dec, 7:00 PM – 9:00 PM", "Sun 20 Dec, all day".
  String get when {
    final from = DateTime.tryParse(start);
    final to = DateTime.tryParse(end);
    if (from == null || to == null) return start;
    final day = DateFormat('EEE d MMM');
    final sameDay =
        from.year == to.year && from.month == to.month && from.day == to.day;
    if (allDay) {
      return sameDay
          ? '${day.format(from)}, all day'
          : '${day.format(from)} – ${day.format(to)}';
    }
    final time = DateFormat('h:mm a');
    return '${day.format(from)}, ${time.format(from)} – '
        '${sameDay ? '' : '${day.format(to)}, '}${time.format(to)}';
  }

  factory CalendarEvent.fromJson(Map<String, dynamic> j) => CalendarEvent(
    id: '${j['id']}',
    title: j['title'] as String? ?? '',
    start: j['start'] as String? ?? '',
    end: j['end'] as String? ?? '',
    location: j['location'] as String?,
    link: j['link'] as String?,
    removed: j['removed'] == true,
    status: j['status'] as String?,
    provider: j['provider'] as String?,
  );
}
