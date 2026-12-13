import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mobx/mobx.dart';

import '../../../core/network/secure_storage_service.dart';
import '../data/microsoft_auth_service.dart';

part 'outlook_store.g.dart';

/// Whether Chingu may use the user's Outlook calendar. The Microsoft refresh
/// token stays in the phone's keychain; a short-lived access token goes along
/// with a message, and the server never stores it.
class OutlookStore = OutlookStoreBase with _$OutlookStore;

abstract class OutlookStoreBase with Store {
  OutlookStoreBase({required this.microsoft, required this.storage});

  final MicrosoftAuthService microsoft;
  final SecureStorageService storage;

  @observable
  bool connected = false;

  @observable
  bool busy = false;

  @observable
  String? error;

  String? _userId;
  MicrosoftTokens? _tokens;

  String get _key => 'outlook_refresh_$_userId';

  @action
  Future<void> load(String userId) async {
    if (_userId == userId) return;
    _userId = userId;
    connected = (await storage.read(_key)) != null;
  }

  /// Shows Microsoft's sign-in. Returns true once connected.
  @action
  Future<bool> connect() async {
    if (busy) return false;
    busy = true;
    error = null;
    try {
      final t = await microsoft.connect();
      if (t == null) return false; // cancelled
      await _keep(t);
      connected = true;
      return true;
    } on MicrosoftNotConfigured {
      error = 'Outlook isn’t set up in this version of the app yet.';
    } on PlatformException catch (e) {
      debugPrint('[Chingu] outlook sign-in failed: $e');
      error = 'Microsoft didn’t allow calendar access. Please try again.';
    } finally {
      busy = false;
    }
    return false;
  }

  @action
  Future<void> disconnect() async {
    connected = false;
    _tokens = null;
    await storage.remove(_key);
  }

  /// An access token to send along, or null when Outlook isn't connected.
  Future<String?> token() async {
    if (!connected) return null;
    final t = _tokens;
    if (t != null &&
        t.expires.isAfter(DateTime.now().add(const Duration(minutes: 2)))) {
      return t.access;
    }
    final refresh = await storage.read(_key);
    if (refresh == null) {
      runInAction(() => connected = false);
      return null;
    }
    try {
      final fresh = await microsoft.refresh(refresh);
      if (fresh == null) {
        await disconnect();
        return null;
      }
      await _keep(fresh);
      return fresh.access;
    } catch (e) {
      // Offline or not set up: chat without Outlook.
      debugPrint('[Chingu] no outlook token: $e');
      return null;
    }
  }

  Future<void> _keep(MicrosoftTokens t) async {
    _tokens = t;
    if (t.refresh != null) await storage.write(_key, t.refresh!);
  }

  @action
  void reset() {
    _userId = null;
    _tokens = null;
    connected = false;
    busy = false;
    error = null;
  }
}
