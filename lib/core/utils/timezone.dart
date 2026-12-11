import 'package:flutter_timezone/flutter_timezone.dart';

String? _cached;

/// The device's IANA time zone (e.g. "Asia/Kolkata"), so "tonight" means the
/// user's tonight. Null if the platform can't tell us.
Future<String?> deviceTimezone() async {
  if (_cached != null) return _cached;
  try {
    _cached = (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    _cached = null;
  }
  return _cached;
}
