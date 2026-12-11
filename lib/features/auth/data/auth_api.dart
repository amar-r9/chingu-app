import '../../../core/network/api_client.dart';
import 'auth_models.dart';

/// Chingu's own Google sign-in (FLUTTER_API.md section 2).
class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<AuthResult> signInWithGoogle(String idToken) async {
    final data = await _client.post(
      '/chingu/auth/google',
      body: {'idToken': idToken},
      auth: false,
    );
    return AuthResult.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<ChinguUser> me() async {
    final data = await _client.get('/chingu/me');
    return ChinguUser.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<void> logout(String refreshToken) => _client.post(
    '/chingu/auth/logout',
    body: {'refreshToken': refreshToken},
    auth: false,
  );

  /// Deletes the Chingu account, its chats and memories, and signs out everywhere.
  Future<void> deleteAccount() => _client.delete('/chingu/me');

  Future<Map<String, dynamic>> health() async =>
      ((await _client.get('/chingu/health', auth: false)) as Map)
          .cast<String, dynamic>();
}
