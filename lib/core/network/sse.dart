import 'dart:async';
import 'dart:convert';

/// One server-sent event from the chat stream.
class ChinguEvent {
  ChinguEvent(this.name, this.data);

  /// state, delta, card, done or error.
  final String name;
  final Map<String, dynamic> data;

  @override
  String toString() => 'ChinguEvent($name, $data)';
}

/// Turns a `text/event-stream` byte stream into [ChinguEvent]s.
/// Handles multi-line `data:` fields, comments and CRLF line endings.
Stream<ChinguEvent> parseSse(Stream<List<int>> bytes) async* {
  var name = '';
  final data = StringBuffer();
  var hasData = false;

  await for (final line
      in bytes.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (hasData) {
        final decoded = _decode(data.toString());
        if (decoded != null) {
          yield ChinguEvent(name.isEmpty ? 'message' : name, decoded);
        }
      }
      name = '';
      data.clear();
      hasData = false;
    } else if (line.startsWith(':')) {
      continue; // comment / keep-alive
    } else if (line.startsWith('event:')) {
      name = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      var value = line.substring(5);
      if (value.startsWith(' ')) value = value.substring(1);
      if (hasData) data.write('\n');
      data.write(value);
      hasData = true;
    }
  }
  // A final event without a trailing blank line.
  if (hasData) {
    final decoded = _decode(data.toString());
    if (decoded != null) {
      yield ChinguEvent(name.isEmpty ? 'message' : name, decoded);
    }
  }
}

Map<String, dynamic>? _decode(String raw) {
  try {
    final v = jsonDecode(raw);
    return v is Map<String, dynamic> ? v : {'value': v};
  } on FormatException {
    return null;
  }
}
