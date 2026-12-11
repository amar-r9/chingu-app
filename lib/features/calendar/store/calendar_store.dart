import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mobx/mobx.dart';

import '../../../core/network/secure_storage_service.dart';
import '../../auth/data/google_auth_service.dart';

part 'calendar_store.g.dart';

/// Whether Chingu may use the user's Google Calendar, and the short-lived
/// token for it. The token comes from Google on the phone, goes along with a
/// message, and is stored neither here nor on the server.
class CalendarStore = CalendarStoreBase with _$CalendarStore;

abstract class CalendarStoreBase with Store {
  CalendarStoreBase({required this.google, required this.storage});

  final GoogleAuthService google;
  final SecureStorageService storage;

  /// Google's tokens last an hour; one older than this is swapped first.
  static const _tokenLife = Duration(minutes: 50);

  @observable
  bool connected = false;

  @observable
  bool busy = false;

  @observable
  String? error;

  String? _userId;
  String? _token;
  DateTime? _tokenSeen;

  String get _key => 'calendar_connected_$_userId';

  @action
  Future<void> load(String userId) async {
    if (_userId == userId) return;
    _userId = userId;
    connected = await storage.readFlag(_key);
  }

  /// Shows Google's permission screen. Returns true once connected.
  @action
  Future<bool> connect() async {
    if (busy) return false;
    busy = true;
    error = null;
    try {
      _keep(await google.requestCalendar());
      if (_token == null) return false; // cancelled
      connected = true;
      await storage.writeFlag(_key, true);
      return true;
    } on GoogleSignInNotConfigured {
      error = 'Google isn’t set up in this version of the app yet.';
    } on GoogleSignInException catch (e) {
      debugPrint('[Chingu] calendar permission failed: $e');
      error = 'Google didn’t allow calendar access. Please try again.';
    } catch (e) {
      debugPrint('[Chingu] calendar permission failed: $e');
      error = 'Something went wrong. Please try again.';
    } finally {
      busy = false;
    }
    return false;
  }

  /// Stops using the calendar. Events already added stay.
  @action
  Future<void> disconnect() async {
    connected = false;
    _token = null;
    await storage.writeFlag(_key, false);
  }

  /// A token to send along, or null when the calendar isn't connected. Never
  /// shows anything; a permission withdrawn at Google disconnects here too.
  Future<String?> token() async {
    if (!connected) return null;
    try {
      var token = await google.calendarToken();
      final old =
          token != null &&
          token == _token &&
          DateTime.now().difference(_tokenSeen!) > _tokenLife;
      if (old) {
        await google.dropToken(token);
        token = await google.calendarToken();
      }
      if (token == null) {
        runInAction(() => connected = false);
        await storage.writeFlag(_key, false);
        return null;
      }
      _keep(token);
      return token;
    } catch (e) {
      // Offline, or Google Play services busy: chat without the calendar.
      debugPrint('[Chingu] no calendar token: $e');
      return null;
    }
  }

  void _keep(String? token) {
    if (token != _token) _tokenSeen = DateTime.now();
    _token = token;
  }

  @action
  void reset() {
    connected = false;
    busy = false;
    error = null;
    _userId = null;
    _token = null;
  }
}
