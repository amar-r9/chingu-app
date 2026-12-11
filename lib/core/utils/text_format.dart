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
