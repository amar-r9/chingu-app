import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../config/environment.dart';
import 'api_exception.dart';
import 'secure_storage_service.dart';
import 'sse.dart';

typedef Json = Map<String, dynamic>;

/// HTTP client for Chingu. Adds the Bearer token, unwraps the
/// `{success, data}` envelope, refreshes the access token once on a 401
/// (single-flight, as the backend requires), and signs out if that fails.
/// Never signs out on 403 or 503.
class ApiClient {
  ApiClient({required SecureStorageService storage, http.Client? client})
    : _storage = storage,
      _client = client ?? http.Client();

  final SecureStorageService _storage;
  final http.Client _client;

  /// Called when the session can't be refreshed. Set in bootstrap.
  static Future<void> Function()? onSessionExpired;

  static const _timeout = Duration(seconds: 30);
  static const streamTimeout = Duration(seconds: 90);

  String? _access;
  String? _refresh;
  Future<bool>? _refreshInFlight;

  /// True when the last refresh was refused by the server (or there was no
  /// refresh token). A refresh that failed on the network does not sign out.
  bool _refreshRejected = false;

  String get baseUrl => Environment.config.baseUrl;
  bool get hasSession => (_access ?? '').isNotEmpty;

  Uri uri(String path, [Map<String, dynamic>? query]) {
    final u = Uri.parse('$baseUrl$path');
    if (query == null || query.isEmpty) return u;
    return u.replace(
      queryParameters: {
        ...u.queryParameters,
        ...query.map((k, v) => MapEntry(k, '$v')),
      },
    );
  }

  Future<void> loadTokens() async {
    _access = await _storage.accessToken();
    _refresh = await _storage.refreshToken();
  }

  Future<void> setTokens(String access, String refresh) async {
    _access = access;
    _refresh = refresh;
    await _storage.saveTokens(access: access, refresh: refresh);
  }

  void clearTokens() {
    _access = null;
    _refresh = null;
  }

  String? get refreshToken => _refresh;

  // ---------------------------------------------------------------------------
  // Public calls
  // ---------------------------------------------------------------------------

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) => _send('GET', path, query: query, auth: auth);

  Future<dynamic> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) =>
      _send('DELETE', path, body: body);

  /// POSTs [body] and yields server-sent events. Errors found before the
  /// stream starts (401, 404, 429...) are thrown as [ApiException].
  Stream<ChinguEvent> postStream(String path, {required Object body}) async* {
    Future<http.StreamedResponse> doSend() {
      final req = http.Request('POST', uri(path))
        ..headers.addAll(_headers(auth: true, accept: 'text/event-stream'))
        ..body = jsonEncode(body);
      return _client.send(req).timeout(_timeout);
    }

    http.StreamedResponse res;
    try {
      res = await doSend();
      if (res.statusCode == 401 && await _refreshOnce()) {
        await res.stream.drain<void>();
        res = await doSend();
      }
    } on SocketException {
      throw ApiException.network();
    } on http.ClientException {
      throw ApiException.network();
    } on TimeoutException {
      throw ApiException.network();
    }

    if (res.statusCode != 200) {
      final text = await res.stream.bytesToString();
      final err = ApiException.fromBody(res.statusCode, _tryJson(text));
      if (res.statusCode == 401) await _expire();
      throw err;
    }
    yield* parseSse(res.stream.timeout(streamTimeout));
  }

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  Map<String, String> _headers({
    required bool auth,
    String accept = 'application/json',
  }) => {
    'Content-Type': 'application/json',
    'Accept': accept,
    if (auth && hasSession) 'Authorization': 'Bearer $_access',
  };

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) async {
    Future<http.Response> doSend() {
      final req = http.Request(method, uri(path, query))
        ..headers.addAll(_headers(auth: auth));
      if (body != null) req.body = jsonEncode(body);
      return _client.send(req).then(http.Response.fromStream).timeout(_timeout);
    }

    http.Response res;
    try {
      res = await doSend();
      if (auth && res.statusCode == 401 && await _refreshOnce()) {
        res = await doSend();
      }
    } on SocketException {
      throw ApiException.network();
    } on http.ClientException {
      throw ApiException.network();
    } on TimeoutException {
      throw ApiException.network();
    }

    final json = _tryJson(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (json is Map<String, dynamic>) {
        if (json['success'] == false) {
          throw ApiException.fromBody(res.statusCode, json);
        }
        return json.containsKey('data') ? json['data'] : json;
      }
      return null; // 204 or empty body
    }
    if (auth && res.statusCode == 401) await _expire();
    throw ApiException.fromBody(res.statusCode, json);
  }

  Object? _tryJson(String text) {
    if (text.trim().isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  /// Only one refresh at a time: the backend ends the session if an old
  /// refresh token is reused after its 60 second grace period.
  Future<bool> _refreshOnce() => _refreshInFlight ??= _performRefresh()
      .whenComplete(() => _refreshInFlight = null);

  Future<bool> _performRefresh() async {
    _refreshRejected = false;
    final token = _refresh ?? await _storage.refreshToken();
    if (token == null || token.isEmpty) {
      _refreshRejected = true;
      return false;
    }
    try {
      final res = await _client
          .post(
            uri('/chingu/auth/refresh'),
            headers: _headers(auth: false),
            body: jsonEncode({'refreshToken': token}),
          )
          .timeout(_timeout);
      if (res.statusCode != 200) {
        debugPrint('[Chingu] refresh failed: ${res.statusCode}');
        _refreshRejected = res.statusCode == 401 || res.statusCode == 400;
        return false;
      }
      final json = _tryJson(res.body);
      final data = json is Map<String, dynamic>
          ? (json['data'] ?? json) as Json
          : null;
      final access = data?['accessToken'] as String?;
      final refresh = data?['refreshToken'] as String?;
      if (access == null || refresh == null) return false;
      await setTokens(access, refresh);
      return true;
    } catch (e) {
      debugPrint('[Chingu] refresh error: $e');
      return false;
    }
  }

  Future<void> _expire() async {
    if (!_refreshRejected) return; // network trouble: keep the user signed in
    clearTokens();
    await onSessionExpired?.call();
  }
}
