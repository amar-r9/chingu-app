import 'dart:io';

import 'package:chingu/config/environment.dart';
import 'package:chingu/core/animation/chingu_animation.dart';
import 'package:chingu/core/di/di.dart';
import 'package:chingu/core/routes/app_router.dart';
import 'package:chingu/core/theme/app_theme.dart';
import 'package:chingu/features/auth/data/google_auth_service.dart';
import 'package:chingu/core/voice/voice_input.dart';
import 'package:chingu/features/auth/store/auth_store.dart';
import 'package:chingu/features/place/data/place_lookup.dart';
import 'package:chingu/features/reminders/data/reminder_models.dart';
import 'package:chingu/features/reminders/data/reminder_scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';

/// Google without the phone: hands out calendar tokens once allowed.
class FakeGoogle extends GoogleAuthService {
  bool allowed = false;

  /// What the user taps on Google's permission screen.
  bool willAllow = true;
  String token = 'cal-1';

  @override
  Future<String?> requestCalendar() async {
    allowed = willAllow;
    return calendarToken();
  }

  @override
  Future<String?> calendarToken() async => allowed ? token : null;

  @override
  Future<void> dropToken(String old) async => token = 'cal-2';

  @override
  Future<void> signOut() async {}
}

/// A microphone that "hears" [words].
class FakeVoice implements VoiceInput {
  String words = 'find me a quiet cafe';
  bool available = true;
  VoidCallback? _done;

  @override
  Future<bool> start({
    required void Function(String text) onText,
    required VoidCallback onDone,
  }) async {
    if (!available) return false;
    _done = onDone;
    onText(words);
    return true;
  }

  @override
  Future<void> stop() async {
    _done?.call();
    _done = null;
  }
}

class FakePlace implements PlaceLookup {
  String? city = 'Hyderabad';

  @override
  Future<String> cityOnce() async =>
      city ?? (throw PlaceLookupException(LookupFailure.denied));
}

class FakeReminders implements ReminderScheduler {
  bool allowed = true;
  final scheduled = <String, Reminder>{};

  @override
  Future<bool> allow() async => allowed;

  @override
  Future<void> schedule(Reminder r) async => scheduled[r.id] = r;

  @override
  Future<void> cancel(String id) async => scheduled.remove(id);
}

bool _fontsLoaded = false;

Future<void> loadFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  Future<ByteData> bytes(String f) async =>
      ByteData.view(File('test/fonts/$f').readAsBytesSync().buffer);
  final roboto = FontLoader('Roboto')
    ..addFont(bytes('Roboto-Regular.ttf'))
    ..addFont(bytes('Roboto-Medium.ttf'))
    ..addFont(bytes('Roboto-Bold.ttf'));
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(bytes('MaterialIcons-Regular.otf'))).load();
}

/// Signs in a fake user, wires DI to [backend], and pumps the app at [route]
/// on a 393 x 852 logical-pixel phone.
Future<void> pumpApp(
  WidgetTester tester,
  FakeBackend backend, {
  required String route,
  bool signedIn = true,
  bool onboarded = true,
  FakeGoogle? google,
  FakeVoice? voice,
  FakePlace? place,
  FakeReminders? reminders,
}) async {
  await loadFonts();
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);

  FlutterSecureStorage.setMockInitialValues({
    if (signedIn) 'chingu_access_token': 'a1',
    if (signedIn) 'chingu_refresh_token': 'r1',
    if (signedIn)
      'chingu_user':
          '{"id":"u1","name":"Amar Reddy","email":"amar@example.com"}',
    if (onboarded) 'onboarding_done_u1': 'true',
    if (google?.allowed ?? false) 'calendar_connected_u1': 'true',
  });
  Environment.setEnvironment(environment: EnvironmentType.dev);
  await getIt.reset();
  await initDI(
    httpClient: backend.client,
    google: google ?? FakeGoogle(),
    voice: voice ?? FakeVoice(),
    placeLookup: place ?? FakePlace(),
    reminders: reminders ?? FakeReminders(),
  );
  await getIt<AuthStore>().restoreSession();

  final router = createRouter(initialLocation: route);
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    ),
  );
  // Decode images for real (they don't decode in fake async).
  await tester.runAsync(() async {
    final ctx = tester.element(find.byType(Navigator).first);
    for (final a in ChinguAnimation.values) {
      await precacheImage(AssetImage(a.asset), ctx);
    }
    for (final img in const [
      'cinema',
      'reading',
      'balcony_herbs',
      'thai_food',
      'evening_walk',
      'groceries',
      'movie_keyart',
      'order_ingredients',
    ]) {
      await precacheImage(AssetImage('assets/images/$img.png'), ctx);
    }
  });
  await settle(tester);
}

/// Pumps frames for a while; idle animations loop, so pumpAndSettle can't be used.
Future<void> settle(WidgetTester tester, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    // Let real I/O (fake HTTP responses, image decoding) make progress.
    if (i % 4 == 0) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump(const Duration(milliseconds: 50));
}
