import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A tiny in-memory Chingu backend for widget tests.
class FakeBackend {
  final requests = <http.Request>[];
  final conversations = <Map<String, dynamic>>[];
  final messages = <String, List<Map<String, dynamic>>>{};
  final memories = <Map<String, dynamic>>[];
  String replyText =
      'A movie night sounds fun. Want a clever mystery with a little humor?';
  List<Map<String, dynamic>> replyCards = [];

  /// Sent before the reply, as when Chingu looks something up first.
  String? lookup;
  final suggestions = <Map<String, dynamic>>[];
  int refreshCalls = 0;
  bool memoryPaused = false;
  String? city;
  bool expireAccessOnce = false;

  Map<String, dynamic> _ok(Object? data) => {
    'success': true,
    'data': data,
    'timestamp': 'now',
  };

  http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  late final client = MockClient((req) async {
    requests.add(req);
    final path = req.url.path.replaceFirst('/api', '');
    final m = req.method;

    if (expireAccessOnce && path != '/chingu/auth/refresh') {
      expireAccessOnce = false;
      return _json({
        'success': false,
        'errorCode': 'UNAUTHORIZED',
        'message': 'Expired',
      }, 401);
    }
    if (path == '/chingu/auth/refresh') {
      refreshCalls++;
      return _json(
        _ok({
          'accessToken': 'a2',
          'refreshToken': 'r2',
          'expiresIn': 3600,
          'isNewUser': false,
          'user': {'id': 'u1'},
        }),
      );
    }
    if (path == '/chingu/conversations' && m == 'GET') {
      return _json(
        _ok({
          'content': conversations,
          'totalElements': conversations.length,
          'page': 0,
          'size': 1,
        }),
      );
    }
    if (path == '/chingu/conversations' && m == 'POST') {
      final c = {
        'id': 'c${conversations.length + 1}',
        'createdAt': '2026-12-11T09:00:00Z',
      };
      conversations.insert(0, c);
      return _json(_ok(c), 201);
    }
    final msgMatch = RegExp(
      r'^/chingu/conversations/([^/]+)/messages(/stream)?$',
    ).firstMatch(path);
    if (msgMatch != null && m == 'GET') {
      final list = messages[msgMatch.group(1)] ?? [];
      return _json(
        _ok({'content': list.reversed.toList(), 'page': 0, 'size': 50}),
      );
    }
    if (msgMatch != null && msgMatch.group(2) != null) {
      final id = msgMatch.group(1)!;
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      final list = messages.putIfAbsent(id, () => []);
      final user = {
        'id': 'm${list.length + 1}',
        'role': 'USER',
        'content': body['content'],
        'cards': [],
      };
      final reply = {
        'id': 'm${list.length + 2}',
        'role': 'ASSISTANT',
        'content': replyText,
        'cards': replyCards,
      };
      list
        ..add(user)
        ..add(reply);
      final half = replyText.length ~/ 2;
      final sse = StringBuffer()
        ..write('event: state\ndata: {"state":"thinking"}\n\n')
        ..write(
          lookup == null
              ? ''
              : 'event: delta\ndata: {"text":"One moment."}\n\n'
                    'event: state\ndata: {"state":"$lookup"}\n\n',
        )
        ..write(
          'event: delta\ndata: ${jsonEncode({'text': replyText.substring(0, half)})}\n\n',
        )
        ..write(
          'event: delta\ndata: ${jsonEncode({'text': replyText.substring(half)})}\n\n',
        );
      for (final card in replyCards) {
        sse.write('event: card\ndata: ${jsonEncode(card)}\n\n');
      }
      sse.write(
        'event: done\ndata: ${jsonEncode({'userMessage': user, 'reply': reply})}\n\n',
      );
      return http.Response(
        sse.toString(),
        200,
        headers: {'content-type': 'text/event-stream; charset=utf-8'},
      );
    }
    if (path == '/chingu/memories' && m == 'GET') {
      final status = req.url.queryParameters['status'] ?? 'APPROVED';
      return _json(_ok(memories.where((x) => x['status'] == status).toList()));
    }
    if (path == '/chingu/memories' && m == 'POST') {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      for (final x in body['memories'] as List) {
        memories.add({
          ...x as Map<String, dynamic>,
          'id': 'mem${memories.length + 1}',
          'status': 'APPROVED',
        });
      }
      return _json(_ok(null), 201);
    }
    final approve = RegExp(
      r'^/chingu/memories/([^/]+)/approve$',
    ).firstMatch(path);
    if (approve != null) {
      final mem = memories.firstWhere((x) => x['id'] == approve.group(1));
      mem['status'] = 'APPROVED';
      return _json(_ok(mem));
    }
    final one = RegExp(r'^/chingu/memories/([^/]+)$').firstMatch(path);
    if (one != null && m == 'DELETE') {
      memories.removeWhere((x) => x['id'] == one.group(1));
      return http.Response('', 204);
    }
    final confirm = RegExp(
      r'^/chingu/calendar/proposals/([^/]+)/confirm$',
    ).firstMatch(path);
    if (confirm != null) {
      final ev =
          replyCards.firstWhere(
                (c) => (c['event'] as Map?)?['id'] == confirm.group(1),
              )['event']
              as Map;
      return _json(
        _ok(
          {
            ...ev,
            'id': 'added-${ev['id']}',
            'link': 'https://calendar.google.com/event?eid=2',
            'removed': false,
          }..remove('status'),
        ),
      );
    }
    if (RegExp(r'^/chingu/calendar/proposals/[^/]+$').hasMatch(path) &&
        m == 'DELETE') {
      return http.Response('', 204);
    }
    if (path == '/chingu/me/place') {
      if (m == 'PUT') {
        final c = (jsonDecode(req.body) as Map)['city'] as String?;
        city = (c == null || c.trim().isEmpty) ? null : c.trim();
      }
      return _json(_ok({'city': city}));
    }
    final rem = RegExp(
      r'^/chingu/reminders/([^/]+)(/confirm)?$',
    ).firstMatch(path);
    if (rem != null) {
      if (rem.group(2) != null) {
        final r =
            replyCards.firstWhere(
                  (c) => (c['reminder'] as Map?)?['id'] == rem.group(1),
                )['reminder']
                as Map;
        return _json(_ok({...r, 'status': 'SET'}));
      }
      return http.Response('', 204);
    }
    if (path == '/chingu/reminders') return _json(_ok(<Object>[]));
    if (path == '/chingu/me/memory-settings') {
      if (m == 'PUT') {
        memoryPaused = (jsonDecode(req.body) as Map)['paused'] == true;
      }
      return _json(_ok({'paused': memoryPaused}));
    }
    if (path == '/chingu/suggestions') return _json(_ok(suggestions));
    final undo = RegExp(
      r'^/chingu/calendar/events/([^/]+)/undo$',
    ).firstMatch(path);
    if (undo != null) {
      final event = replyCards.firstWhere(
        (c) => (c['event'] as Map?)?['id'] == undo.group(1),
      )['event'];
      return _json(_ok({...event as Map, 'removed': true}));
    }
    if (path == '/chingu/me') {
      return _json(
        _ok({'id': 'u1', 'name': 'Amar Reddy', 'email': 'amar@example.com'}),
      );
    }
    return _json({
      'success': false,
      'errorCode': 'RESOURCE_NOT_FOUND',
      'message': 'Not found: $m $path',
    }, 404);
  });
}

const dune = {
  'kind': 'MOVIE',
  'title': 'Dune: Part Three',
  'date': '2099-12-18',
  'detail': 'Science fiction',
  'reason': 'You like science fiction.',
  'url': 'https://en.wikipedia.org/wiki/Dune:_Part_Three',
  'source': 'Wikipedia',
  'prompt': 'Tell me about Dune: Part Three.',
};

const match = {
  'kind': 'SPORT',
  'title': 'India vs Sri Lanka',
  'date': '2026-12-20',
  'startsAt': '2026-12-20T13:30:00Z',
  'detail': 'Cricket',
  'reason': 'You follow Indian cricket.',
  'source': 'TheSportsDB',
  'prompt': 'Tell me about India vs Sri Lanka.',
};

const dinner = {
  'type': 'calendar_event',
  'event': {
    'id': 'e1',
    'title': 'Dinner with Mom',
    'start': '2026-12-19T19:00',
    'end': '2026-12-19T21:00',
    'timeZone': 'Asia/Kolkata',
    'location': 'Aminia, Kolkata',
    'link': 'https://calendar.google.com/event?eid=1',
    'removed': false,
  },
};

const askToRemember = {
  'type': 'memory_proposal',
  'memory': {
    'id': 'p1',
    'text': 'Likes witty mysteries that aren’t too dark',
    'category': 'MOVIES',
    'status': 'PENDING',
  },
};

const dinnerProposal = {
  'type': 'calendar_proposal',
  'event': {
    'id': 'cp1',
    'title': 'Dinner with Mom',
    'start': '2026-12-19T19:00',
    'end': '2026-12-19T21:00',
    'timeZone': 'Asia/Kolkata',
    'location': 'Aminia, Kolkata',
    'status': 'PENDING',
  },
};

const walkReminder = {
  'type': 'reminder_proposal',
  'reminder': {
    'id': 'r1',
    'text': 'Evening walk by the lake',
    'at': '2099-12-18T18:00',
    'timeZone': 'Asia/Kolkata',
    'status': 'PENDING',
  },
};

const movieOptions = {
  'type': 'movie_options',
  'movies': [
    {
      'id': 'tmdb-1',
      'title': 'See How They Run',
      'year': 2022,
      'detail': 'Mystery-comedy · playful whodunit',
      'overview':
          'In 1950s London, a film rights deal turns into a murder case.',
      'runtimeMinutes': 98,
      'rating': 'PG-13',
      'posterUrl': null,
      'where': 'Disney+ Hotstar',
      'url': 'https://www.themoviedb.org/movie/1',
      'reason': 'You like witty mysteries.',
    },
    {
      'id': 'tmdb-2',
      'title': 'Knives Out',
      'year': 2019,
      'detail': 'Mystery · sharp humor · ensemble cast',
      'runtimeMinutes': 130,
      'where': 'Prime Video',
    },
  ],
};

const thaiRecipe = {
  'type': 'recipe',
  'recipe': {
    'id': 'rcp-1',
    'title': 'Thai basil chicken bowl',
    'detail': 'Mild-spice version · rice and egg',
    'minutes': 35,
    'servings': 2,
    'ingredients': [
      {'name': 'Chicken breast', 'quantity': '500 g'},
      {'name': 'Jasmine rice', 'quantity': '500 g'},
      {'name': 'Thai basil', 'quantity': '1 bunch'},
      {'name': 'Eggs', 'quantity': '2'},
    ],
    'steps': ['Cook the rice.', 'Stir-fry the chicken with basil.'],
    'imageUrl': null,
  },
};
