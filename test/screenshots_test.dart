// Renders every screen at 393 x 852 for visual review against the designs.
// Run with:  SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
// Output: test/screenshots/*.png (not committed).
import 'dart:io';

import 'package:chingu/core/routes/app_routes.dart';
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
    await pumpApp(
      t,
      FakeBackend(),
      route: '${AppRoutes.interests}?topic=Movies',
    );
    await t.tap(find.text('Books'));
    await t.tap(find.text('Gardening'));
    await settle(t, 500);
    await t.tap(find.text('Continue · 3 picked'));
    await settle(t, 2000);
    await _shot(t, '03-memory-choice');
  }, skip: _skip);

  testWidgets('04 first chat', (t) async {
    await pumpApp(
      t,
      FakeBackend(),
      route: '${AppRoutes.interests}?topic=Movies',
    );
    await t.tap(find.text('Books'));
    await settle(t, 500);
    await t.tap(find.text('Continue · 2 picked'));
    await settle(t, 2000);
    await t.tap(find.text('Continue without remembering'));
    await settle(t, 2000);
    await _shot(t, '04-first-chat');
  }, skip: _skip);

  testWidgets('05 chat home', (t) async {
    await pumpApp(t, FakeBackend(), route: AppRoutes.chat);
    await _shot(t, '05-chat-home');
  }, skip: _skip);

  testWidgets('05a chat home with suggestions', (t) async {
    await pumpApp(
      t,
      FakeBackend()..suggestions.addAll([dune, match]),
      route: AppRoutes.chat,
    );
    await t.drag(find.byType(Scrollable).first, const Offset(0, -260));
    await settle(t, 500);
    await _shot(t, '05a-suggestions');
  }, skip: _skip);

  testWidgets('05b live chat with cards', (t) async {
    final b = FakeBackend()
      ..replyText =
          'Want me to put dinner with Mom in your calendar for Saturday?'
      ..replyCards = [askToRemember, dinnerProposal];
    await pumpApp(
      t,
      b,
      route: AppRoutes.chat,
      google: FakeGoogle()..allowed = true,
    );
    await t.enterText(
      find.byType(TextField),
      'Dinner with Mom on Saturday at 7, then a witty mystery.',
    );
    await settle(t, 300);
    await t.tap(find.bySemanticsLabel('Send message'));
    await settle(t, 5000);
    await _shot(t, '05b-live-chat');
    await t.tap(find.text('Add to calendar'));
    await settle(t, 600);
    await _shot(t, '05c-event-added');
  }, skip: _skip);

  testWidgets('05d playlist reply', (t) async {
    final b = FakeBackend()
      ..replyText =
          'Here’s a calm one for tonight.\n\nSoft focus\n'
          '1. Holocene — Bon Iver\nhttps://music.youtube.com/search?q=Holocene%20Bon%20Iver · https://open.spotify.com/search/Holocene%20Bon%20Iver\n'
          '2. Re: Stacks — Bon Iver\nhttps://music.youtube.com/search?q=Re%3A%20Stacks · https://open.spotify.com/search/Re%3A%20Stacks';
    await pumpApp(t, b, route: AppRoutes.chat);
    await t.enterText(
      find.byType(TextField),
      'Make me a "Soft focus" playlist',
    );
    await settle(t, 300);
    await t.tap(find.bySemanticsLabel('Send message'));
    await settle(t, 6000);
    await _shot(t, '05d-playlist');
  }, skip: _skip);

  testWidgets('05e reminder', (t) async {
    final b = FakeBackend()
      ..replyText = 'An evening walk by the lake sounds lovely. Want a nudge?'
      ..replyCards = [walkReminder];
    await pumpApp(t, b, route: AppRoutes.chat);
    await t.enterText(
      find.byType(TextField),
      'Remind me to go for a walk Friday',
    );
    await settle(t, 300);
    await t.tap(find.bySemanticsLabel('Send message'));
    await settle(t, 6000);
    await _shot(t, '05e-reminder');
  }, skip: _skip);

  testWidgets('07 live movie options', (t) async {
    final b = FakeBackend()
      ..replyText = 'I found two lighter mysteries with a little humor.'
      ..replyCards = [movieOptions];
    await pumpApp(t, b, route: AppRoutes.chat);
    await t.tap(find.text('Find a film'));
    await settle(t, 6000);
    await _shot(t, '07-live-movies');
    await t.tap(find.text('Details').first);
    await settle(t, 800);
    await _shot(t, '07b-movie-details');
  }, skip: _skip);

  testWidgets('13-15 live dinner and grocery handoff', (t) async {
    final b = FakeBackend()
      ..replyText =
          'Basil chicken with rice could fit. Want to make it at home?'
      ..replyCards = [thaiRecipe];
    await pumpApp(t, b, route: AppRoutes.chat);
    await t.tap(find.text('Plan dinner'));
    await settle(t, 6000);
    await _shot(t, '13-live-dinner');
    await t.tap(find.text('Make a grocery list'));
    await settle(t, 600);
    await t.ensureVisible(find.textContaining('App handoff only'));
    await settle(t, 600);
    await _shot(t, '14-live-grocery-list');
    await t.tap(find.text('Zepto'));
    await settle(t, 600);
    await t.ensureVisible(find.text('Open Zepto to review'));
    await settle(t, 600);
    await _shot(t, '15-live-handoff');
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
