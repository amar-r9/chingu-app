// Renders every screen at 393 x 852 for visual review against the designs.
// Run with:  SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
// Output: test/screenshots/*.png (not committed).
import 'dart:io';

import 'package:chingu/core/di/di.dart';
import 'package:chingu/core/routes/app_routes.dart';
import 'package:chingu/features/onboarding/store/onboarding_store.dart';
import 'package:chingu/features/preview/view/preview_screen_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_backend.dart';
import 'helpers/harness.dart';

final _skip = !Platform.environment.containsKey('SCREENSHOTS');

Future<void> _shot(WidgetTester tester, String name) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('screenshots/$name.png'),
  );
}

void main() {
  testWidgets('00 sign in', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.signIn, signedIn: false);
    await _shot(t, '00-sign-in');
  }, skip: _skip);

  testWidgets('01 welcome', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.welcome);
    await _shot(t, '01-welcome');
  }, skip: _skip);

  testWidgets('02 interests', (t) async {
    await pumpApp(
      t,
      FakeBackend(),
      route: '${AppRoutes.interests}?topic=Movies',
    );
    await t.tap(find.text('Books'));
    await t.tap(find.text('Gardening'));
    await settle(t, 2000);
    await _shot(t, '02-interests');
  }, skip: _skip);

  testWidgets('03 memory choice', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.splash);
    getIt<OnboardingStore>()
      ..preselect('Movies')
      ..preselect('Books')
      ..preselect('Gardening');
    await pumpApp(t, FakeBackend(), route: AppRoutes.memoryChoice);
    getIt<OnboardingStore>()
      ..preselect('Movies')
      ..preselect('Books')
      ..preselect('Gardening');
    await settle(t, 500);
    await _shot(t, '03-memory-choice');
  }, skip: _skip);

  testWidgets('04 first chat', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.memoryChoice);
    getIt<OnboardingStore>()
      ..preselect('Movies')
      ..preselect('Books')
      ..preselect('Gardening');
    await t.tap(find.text('Continue without remembering'));
    await settle(t, 1500);
    await _shot(t, '04-first-chat');
  }, skip: _skip);

  testWidgets('05 chat home', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.chat);
    await _shot(t, '05-chat-home');
  }, skip: _skip);

  testWidgets('05b live chat with memory question', (t) async {
    final b = FakeBackend()
      ..replyText =
          'Glad it landed! Want me to remember that you like witty mysteries that aren’t too dark?'
      ..memories.add({
        'id': 'p1',
        'text': 'Likes witty mysteries that aren’t too dark',
        'category': 'MOVIES',
        'status': 'PENDING',
      });
    b.replyCard = {'type': 'memory_proposal', 'memory': b.memories.first};
    await pumpApp(t, b, route: AppRoutes.chat);
    await t.enterText(
      find.byType(TextField),
      'See How They Run was a fun pick. The humor was perfect.',
    );
    await settle(t, 300);
    await t.tap(find.bySemanticsLabel('Send message'));
    await settle(t, 5000);
    await _shot(t, '05b-live-chat');
    await t.tap(find.text('Yes, remember'));
    await settle(t, 600);
    await _shot(t, '08-live-memory-saved');
  }, skip: _skip);

  for (final p in previewScreens) {
    testWidgets('${p.id} preview', (t) async {
      await pumpApp(t, FakeBackend(), route: AppRoutes.previewScreen(p.id));
      await settle(t, 2000);
      await _shot(t, '${p.id}-preview');
    }, skip: _skip);
  }

  testWidgets('16 memories', (t) async {
    final b = FakeBackend();
    for (final m in [
      'Witty mysteries',
      'Movies and books',
      'Balcony gardening',
    ]) {
      b.memories.add({
        'id': m,
        'text': m,
        'category': 'OTHER',
        'status': 'APPROVED',
      });
    }
    await pumpApp(t, b, route: AppRoutes.memories);
    await _shot(t, '16-memories');
  }, skip: _skip);

  testWidgets('settings', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.settings);
    await _shot(t, '17-settings');
  }, skip: _skip);
}
