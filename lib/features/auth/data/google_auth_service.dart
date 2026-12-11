import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../config/environment.dart';

class GoogleSignInNotConfigured implements Exception {
  @override
  String toString() => 'Google sign-in is not set up in this build yet.';
}

/// Wraps google_sign_in 7.x: gets a Google ID token for the backend.
class GoogleAuthService {
  bool _initialized = false;

  bool get isConfigured {
    final c = Environment.config;
    if (c.googleServerClientId.isEmpty) return false;
    if (!kIsWeb && Platform.isIOS && c.googleIosClientId.isEmpty) return false;
    return true;
  }

  Future<void> _init() async {
    if (_initialized) return;
    final c = Environment.config;
    await GoogleSignIn.instance.initialize(
      clientId: (!kIsWeb && Platform.isIOS) ? c.googleIosClientId : null,
      serverClientId: c.googleServerClientId,
    );
    _initialized = true;
  }

  /// Shows Google's account picker. Returns the ID token, or null if the user
  /// cancelled.
  Future<String?> signIn() async {
    if (!isConfigured) throw GoogleSignInNotConfigured();
    await _init();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
