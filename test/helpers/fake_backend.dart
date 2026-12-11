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
  Map<String, dynamic>? replyCard;
  int refreshCalls = 0;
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
        'cards': [?replyCard],
      };
      list
        ..add(user)
        ..add(reply);
      final half = replyText.length ~/ 2;
      final sse = StringBuffer()
        ..write('event: state\ndata: {"state":"thinking"}\n\n')
        ..write(
          'event: delta\ndata: ${jsonEncode({'text': replyText.substring(0, half)})}\n\n',
        )
        ..write(
          'event: delta\ndata: ${jsonEncode({'text': replyText.substring(half)})}\n\n',
        );
      if (replyCard != null) {
        sse.write('event: card\ndata: ${jsonEncode(replyCard)}\n\n');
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
