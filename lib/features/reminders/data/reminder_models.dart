import 'package:intl/intl.dart';

/// A reminder Chingu proposed. The phone shows the notification; nothing is
/// scheduled until the user taps Set reminder.
class Reminder {
  Reminder({
    required this.id,
    required this.text,
    required this.at,
    this.timeZone,
    this.status,
  });

  final String id;
  final String text;

  /// Local time, e.g. "2026-12-18T18:00".
  final String at;
  final String? timeZone;

  /// PENDING or SET.
  final String? status;

  bool get isSet => status == 'SET';

  String get when {
    final t = DateTime.tryParse(at);
    return t == null ? at : DateFormat('EEE d MMM, h:mm a').format(t);
  }

  factory Reminder.fromJson(Map<String, dynamic> j) => Reminder(
    id: '${j['id']}',
    text: j['text'] as String? ?? '',
    at: j['at'] as String? ?? '',
    timeZone: j['timeZone'] as String?,
    status: j['status'] as String?,
  );
}
