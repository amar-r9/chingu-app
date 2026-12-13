import 'package:flutter/foundation.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

import '../../../config/environment.dart';

class MicrosoftNotConfigured implements Exception {}

/// Signs in to Microsoft on the phone for Outlook calendar access (Microsoft
/// identity platform, PKCE). Tokens go along with a message, like Google's.
class MicrosoftAuthService {
  MicrosoftAuthService({FlutterAppAuth? appAuth})
    : _appAuth = appAuth ?? const FlutterAppAuth();

  final FlutterAppAuth _appAuth;

  static const redirectUrl = 'msauth.com.meraiapp.chingu://auth';
  static const scopes = [
    'openid',
    'offline_access',
    'User.Read',
    'Calendars.ReadWrite',
  ];
  static const _config = AuthorizationServiceConfiguration(
    authorizationEndpoint:
        'https://login.microsoftonline.com/common/oauth2/v2.0/authorize',
    tokenEndpoint: 'https://login.microsoftonline.com/common/oauth2/v2.0/token',
  );

  String get _clientId {
    final id = Environment.config.microsoftClientId;
    if (id.isEmpty) throw MicrosoftNotConfigured();
    return id;
  }

  /// Shows Microsoft's sign-in and consent. Null if the user cancelled.
  Future<MicrosoftTokens?> connect() async {
    try {
      final r = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          redirectUrl,
          serviceConfiguration: _config,
          scopes: scopes,
          promptValues: ['select_account'],
        ),
      );
      return MicrosoftTokens.from(
        r.accessToken,
        r.refreshToken,
        r.accessTokenExpirationDateTime,
      );
    } on FlutterAppAuthUserCancelledException {
      return null;
    }
  }

  /// A fresh access token from the refresh token. Null if Microsoft said no
  /// (the user removed access).
  Future<MicrosoftTokens?> refresh(String refreshToken) async {
    try {
      final r = await _appAuth.token(
        TokenRequest(
          _clientId,
          redirectUrl,
          serviceConfiguration: _config,
          refreshToken: refreshToken,
          scopes: scopes,
        ),
      );
      return MicrosoftTokens.from(
        r.accessToken,
        r.refreshToken ?? refreshToken,
        r.accessTokenExpirationDateTime,
      );
    } on FlutterAppAuthPlatformException catch (e) {
      debugPrint('[Chingu] outlook refresh refused: $e');
      return null;
    }
  }
}

class MicrosoftTokens {
  MicrosoftTokens(this.access, this.refresh, this.expires);

  final String access;
  final String? refresh;
  final DateTime expires;

  static MicrosoftTokens? from(
    String? access,
    String? refresh,
    DateTime? exp,
  ) => access == null
      ? null
      : MicrosoftTokens(
          access,
          refresh,
          exp ?? DateTime.now().add(const Duration(minutes: 50)),
        );
}
