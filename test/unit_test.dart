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

    test('headset puts it on once, then sways 6-7-8-7 on a loop', () {
      const a = ChinguAnimation.musicDiscovery;
      expect(a.frameAt(0), 0);
      expect(a.frameAt(1100), 6); // inside the 950 ms hold
      expect(a.frameAt(2020), 6); // first sway step
      expect(a.frameAt(2020 + 260), 7);
      expect(a.frameAt(2020 + 580), 8);
      expect(a.frameAt(2020 + 900), 7);
      expect(a.frameAt(2020 + 1220), 6); // loops without the intro
      expect(a.restingFrame, 6);
    });

    test('all 18 handoff animations are wired', () {
      expect(ChinguAnimation.values, hasLength(18));
      for (final a in ChinguAnimation.values) {
        expect(a.frames?.length ?? a.steps, a.steps, reason: a.name);
      }
    });

    test('scenes follow what the chat is about', () {
      expect(
        sceneFor('Help me find a film for tonight.'),
        ChinguAnimation.movieNight,
      );
      expect(
        sceneFor('Help me pick a good book.'),
        ChinguAnimation.bookDiscovery,
      );
      expect(
        sceneFor('Make me a playlist for focus'),
        ChinguAnimation.musicDiscovery,
      );
      expect(
        sceneFor('Thai for dinner, nothing too spicy'),
        ChinguAnimation.cookingWithMusic,
      );
      expect(sceneFor('Order from Swiggy?'), ChinguAnimation.foodOrdering);
      expect(sceneFor('hi'), isNull);
      expect(
        sceneFor('hi', 'An evening walk by the lake?'),
        ChinguAnimation.eveningWalk,
      );
      expect(sceneForKind('SPORT'), ChinguAnimation.liveShow);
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

  test('playlist links become short tappable labels', () {
    const base = TextStyle();
    final spans = linkSpans(
      simpleMarkdownSpans(
        '1. Holocene — Bon Iver https://music.youtube.com/search?q=Holocene · '
        'https://open.spotify.com/search/Holocene.',
        base,
      ),
      const TextStyle(fontWeight: FontWeight.w600),
      (_) {},
    );
    final text = spans.map((s) => s.text).join();
    expect(text, '1. Holocene — Bon Iver YouTube Music · Spotify.');
    expect(spans.where((s) => s.recognizer != null), hasLength(2));
    expect(
      linkLabel(Uri.parse('https://openlibrary.org/works/OL1W')),
      'Open Library',
    );
  });
}
