import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart';

/// Replies are meant to be plain text, but the model sometimes writes
/// `*title*` or `**bold**`. Render those as bold and drop stray markers.
List<TextSpan> simpleMarkdownSpans(String text, TextStyle base) {
  final spans = <TextSpan>[];
  final pattern = RegExp(r'\*\*(.+?)\*\*|\*(\S(?:.*?\S)?)\*|__(.+?)__');
  var last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start)));
    }
    final inner = m.group(1) ?? m.group(2) ?? m.group(3) ?? '';
    spans.add(
      TextSpan(
        text: inner,
        style: base.copyWith(fontWeight: FontWeight.w600),
      ),
    );
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  // Remove leading markdown bullets/headers the model may add.
  return spans
      .map(
        (s) => s.style == null
            ? TextSpan(
                text: s.text!.replaceAll(
                  RegExp(r'^#{1,6}\s+', multiLine: true),
                  '',
                ),
              )
            : s,
      )
      .toList();
}

final _link = RegExp(r'\[([^\]]+)\]\((https?://[^\s)]+)\)|https?://[^\s)\]]+');

/// A short name for a link: "YouTube Music", "Spotify", or the site.
String linkLabel(Uri uri) => switch (uri.host) {
  'music.youtube.com' => 'YouTube Music',
  'open.spotify.com' => 'Spotify',
  'openlibrary.org' => 'Open Library',
  final h => h.startsWith('www.') ? h.substring(4) : h,
};

/// Makes links in plain spans tappable, with a short label instead of the
/// whole URL (playlists come with a YouTube Music and a Spotify search link
/// for each song).
List<TextSpan> linkSpans(
  List<TextSpan> spans,
  TextStyle linkStyle,
  void Function(Uri uri) onTap,
) {
  final out = <TextSpan>[];
  for (final s in spans) {
    final text = s.text;
    if (text == null || !text.contains('http')) {
      out.add(s);
      continue;
    }
    var last = 0;
    for (final m in _link.allMatches(text)) {
      final raw = m.group(2) ?? m.group(0)!;
      final clean = raw.replaceFirst(RegExp(r'[.,;:!?]+$'), '');
      final uri = Uri.tryParse(clean);
      if (uri == null || uri.host.isEmpty) continue;
      if (m.start > last) {
        out.add(TextSpan(text: text.substring(last, m.start), style: s.style));
      }
      final trailing = m.group(2) == null ? raw.substring(clean.length) : '';
      out.add(
        TextSpan(
          text: m.group(1) ?? linkLabel(uri),
          style: (s.style ?? const TextStyle()).merge(linkStyle),
          recognizer: TapGestureRecognizer()..onTap = () => onTap(uri),
        ),
      );
      if (trailing.isNotEmpty) {
        out.add(TextSpan(text: trailing, style: s.style));
      }
      last = m.end;
    }
    if (last < text.length) {
      out.add(TextSpan(text: text.substring(last), style: s.style));
    }
  }
  return out;
}
