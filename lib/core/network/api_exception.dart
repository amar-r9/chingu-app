/// An error from Chingu (or from failing to reach it). [message] is safe to
/// show the user; branch on [code]. See FLUTTER_API.md section 3.
class ApiException implements Exception {
  ApiException({
    required this.status,
    required this.code,
    required this.message,
    this.errors = const [],
  });

  /// HTTP status, or 0 when the server could not be reached.
  final int status;
  final String code;
  final String message;
  final List<String> errors;

  static const unreachable = 'UNREACHABLE';

  bool get isUnauthorized => status == 401;
  bool get isRetryable =>
      status == 0 ||
      status == 503 ||
      code == unreachable ||
      code == 'LLM_UNAVAILABLE';

  /// Builds an exception from a response body. Non-JSON bodies (the plain
  /// 502/503/504 pages from the network in front of Chingu) become
  /// "can't reach Chingu".
  factory ApiException.fromBody(int status, Object? json) {
    if (json is Map<String, dynamic>) {
      return ApiException(
        status: status,
        code: json['errorCode'] as String? ?? 'HTTP_$status',
        message: json['message'] as String? ?? _fallback(status),
        errors:
            (json['errors'] as List?)?.whereType<String>().toList() ?? const [],
      );
    }
    return ApiException(
      status: status,
      code: unreachable,
      message: "Can't reach Chingu right now. Please try again in a moment.",
    );
  }

  factory ApiException.network() => ApiException(
    status: 0,
    code: unreachable,
    message: "Can't reach Chingu. Check your connection and try again.",
  );

  static String _fallback(int status) => status >= 500
      ? 'Something went wrong on our side. Please try again.'
      : 'Something went wrong. Please try again.';

  @override
  String toString() => 'ApiException($status, $code, $message)';
}
