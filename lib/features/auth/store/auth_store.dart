import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mobx/mobx.dart';

import '../../../core/di/di.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/secure_storage_service.dart';
import '../data/auth_api.dart';
import '../data/auth_models.dart';
import '../data/google_auth_service.dart';

part 'auth_store.g.dart';

class AuthStore = AuthStoreBase with _$AuthStore;

abstract class AuthStoreBase with Store {
  AuthStoreBase({
    required this.api,
    required this.client,
    required this.google,
    required this.storage,
  });

  final AuthApi api;
  final ApiClient client;
  final GoogleAuthService google;
  final SecureStorageService storage;

  @observable
  ChinguUser? user;

  @observable
  bool signingIn = false;

  @observable
  String? error;

  /// Set after a sign-in: true when the backend created a new account.
  bool lastSignInWasNew = false;

  @computed
  bool get isSignedIn => user != null && client.hasSession;

  /// Loads tokens saved by a previous launch. Does not hit the network.
  @action
  Future<void> restoreSession() async {
    await client.loadTokens();
    final saved = await storage.user();
    if (client.hasSession && saved != null) {
      user = ChinguUser.fromJson(saved);
    }
  }

  /// Refreshes the profile in the background; harmless if offline.
  Future<void> refreshProfile() async {
    try {
      final me = await api.me();
      runInAction(() => user = me);
      await storage.saveUser(me.toJson());
    } catch (_) {}
  }

  /// Returns true when signed in.
  @action
  Future<bool> signInWithGoogle() async {
    error = null;
    signingIn = true;
    try {
      final idToken = await google.signIn();
      if (idToken == null) return false; // cancelled
      final result = await api.signInWithGoogle(idToken);
      await client.setTokens(result.accessToken, result.refreshToken);
      await storage.saveUser(result.user.toJson());
      lastSignInWasNew = result.isNewUser;
      runInAction(() => user = result.user);
      return true;
    } on GoogleSignInNotConfigured {
      runInAction(
        () => error =
            "Google sign-in isn't set up in this build yet. Add the Google client IDs in lib/config/environment.dart.",
      );
    } on GoogleSignInException catch (e) {
      debugPrint('[Chingu] Google sign-in failed: $e');
      runInAction(
        () => error = "Google sign-in didn't work. Please try again.",
      );
    } on ApiException catch (e) {
      runInAction(
        () => error = switch (e.code) {
          'GOOGLE_SIGN_IN_OFF' =>
            "Google sign-in isn't switched on for Chingu yet. Please try again later.",
          'INVALID_GOOGLE_TOKEN' =>
            "Google couldn't confirm that account. Please try again.",
          _ => e.message,
        },
      );
    } catch (e) {
      debugPrint('[Chingu] sign-in error: $e');
      runInAction(() => error = 'Something went wrong. Please try again.');
    } finally {
      runInAction(() => signingIn = false);
    }
    return false;
  }

  @action
  Future<void> signOut() async {
    final refresh = client.refreshToken;
    if (refresh != null) {
      try {
        await api.logout(refresh);
      } catch (_) {}
    }
    await google.signOut();
    await clearLocalSession();
  }

  /// Deletes the Chingu account on the server, then signs out locally.
  @action
  Future<void> deleteAccount() async {
    await api.deleteAccount();
    await google.signOut();
    await clearLocalSession();
  }

  @action
  Future<void> clearLocalSession() async {
    client.clearTokens();
    await storage.clearSession();
    user = null;
    resetUserStores();
  }
}
