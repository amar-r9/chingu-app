import 'dart:convert';

import 'package:chingu/core/animation/chingu_animation.dart';
import 'package:chingu/core/network/api_exception.dart';
import 'package:chingu/core/network/sse.dart';
import 'package:flutter/painting.dart';
import 'package:chingu/core/utils/text_format.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<List<int>> _bytes(List<String> chunks) =>
    Stream.fromIterable(chunks.map(utf8.encode));

void main() {
  group('parseSse', () {
    test('parses events split across chunks', () async {
      final events = await parseSse(
        _bytes([
          'event: state\ndata: {"state":"thinking"}\n\n',
          'event: delta\nda',
          'ta: {"text":"Hel"}\n\nevent: delta\ndata: {"text":"lo ✨"}\n\n',
          'event: done\r\ndata: {"reply":{"id":"2"}}\r\n\r\n',
        ]),
      ).toList();
      expect(events.map((e) => e.name), ['state', 'delta', 'delta', 'done']);
      expect(events[2].data['text'], 'lo ✨');
      expect((events[3].data['reply'] as Map)['id'], '2');
    });

    test(
      'ignores comments and handles a final event without blank line',
      () async {
        final events = await parseSse(
          _bytes([': keep-alive\n', 'event: error\ndata: {"errorCode":"X"}']),
        ).toList();
        expect(events.single.name, 'error');
        expect(events.single.data['errorCode'], 'X');
      },
    );
  });

  group('ApiException', () {
    test('reads the error envelope', () {
      final e = ApiException.fromBody(429, {
        'success': false,
        'errorCode': 'RATE_LIMIT_EXCEEDED',
        'message': 'Slow down',
      });
      expect(e.code, 'RATE_LIMIT_EXCEEDED');
      expect(e.message, 'Slow down');
    });

    test('treats non-JSON as unreachable', () {
      final e = ApiException.fromBody(502, null);
      expect(e.code, ApiException.unreachable);
      expect(e.isRetryable, isTrue);
    });
  });

  group('ChinguAnimation', () {
    test('one-shot holds its last frame', () {
      const a = ChinguAnimation.welcomeWave;
      expect(a.totalMs, 1010);
      expect(a.frameAt(0), 0);
      expect(a.frameAt(85), 1);
      expect(a.frameAt(5000), 8);
    });

    test('loop wraps around', () {
      const a = ChinguAnimation.idleBlink;
      expect(a.frameAt(a.totalMs + 10), 0);
      expect(a.frameAt(2250), 2);
    });
  });

  test('simple markdown makes *title* bold and drops the stars', () {
    final spans = simpleMarkdownSpans(
      'Try *Knives Out* tonight',
      const TextStyle(),
    );
    expect(spans.map((s) => s.text).join(), 'Try Knives Out tonight');
    expect(spans[1].style?.fontWeight, FontWeight.w600);
  });
}
