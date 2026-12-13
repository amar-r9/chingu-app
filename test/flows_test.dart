import 'dart:convert';

import 'package:chingu/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_backend.dart';
import 'helpers/harness.dart';

Map<String, dynamic> _sent(FakeBackend backend) =>
    jsonDecode(
          backend.requests
              .firstWhere((r) => r.url.path.endsWith('/messages/stream'))
              .body,
        )
        as Map<String, dynamic>;

void main() {
  testWidgets('signed-out users land on Google sign-in', (tester) async {
    final backend = FakeBackend();
    await pumpApp(tester, backend, route: AppRoutes.chat, signedIn: false);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets(
    'onboarding without memory consent saves nothing and sends picks per message',
    (tester) async {
      final backend = FakeBackend();
      await pumpApp(
        tester,
        backend,
        route: AppRoutes.welcome,
        onboarded: false,
      );

      await tester.tap(find.text('Movies'));
      await settle(tester);
      await tester.tap(find.text('Books'));
      await settle(tester);
      await tester.tap(find.text('Continue · 2 picked'));
      await settle(tester);

      // Screen 03: the toggle starts off.
      expect(find.text('Remember these interests?'), findsOneWidget);
      final toggle = tester.widget<Switch>(find.byType(Switch));
      expect(toggle.value, isFalse);
      await tester.tap(find.text('Continue without remembering'));
      await settle(tester);

      expect(
        find.textContaining('Movies and books—such a good mix'),
        findsOneWidget,
      );
      await tester.tap(find.text('Movie night'));
      await settle(tester, 5000);

      expect(
        backend.requests.where(
          (r) => r.method == 'POST' && r.url.path.endsWith('/chingu/memories'),
        ),
        isEmpty,
      );
      expect(_sent(backend)['sessionInterests'], ['Movies', 'Books']);
      expect(find.text(backend.replyText), findsOneWidget);
    },
  );

  testWidgets('turning memory on saves only the picks, as ONBOARDING', (
    tester,
  ) async {
    final backend = FakeBackend();
    await pumpApp(
      tester,
      backend,
      route: '${AppRoutes.interests}?topic=Books',
      onboarded: false,
    );
    await tester.tap(find.text('Continue · 1 picked'));
    await settle(tester);
    await tester.tap(find.byType(Switch));
    await settle(tester, 300);
    await tester.tap(find.text('Continue'));
    await settle(tester, 2500);

    final post = backend.requests.singleWhere(
      (r) => r.method == 'POST' && r.url.path.endsWith('/chingu/memories'),
    );
    expect(jsonDecode(post.body), {
      'memories': [
        {'text': 'likes books', 'category': 'BOOKS', 'source': 'ONBOARDING'},
      ],
    });
    expect(find.textContaining('such a good mix'), findsOneWidget);
  });

  testWidgets('skipping the interests saves nothing', (tester) async {
    final backend = FakeBackend();
    await pumpApp(
      tester,
      backend,
      route: '${AppRoutes.interests}?topic=Books',
      onboarded: false,
    );
    await tester.tap(find.text('Skip for now'));
    await settle(tester);
    await tester.tap(find.text('Continue'));
    await settle(tester, 2500);
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/chingu/memories')),
      isEmpty,
    );
  });

  testWidgets('chat asks "Remember this?" and saves only after Yes', (
    tester,
  ) async {
    final mem = Map<String, dynamic>.of(
      (askToRemember['memory']! as Map).cast(),
    );
    final backend = FakeBackend()
      ..memories.add(mem)
      ..replyCards = [
        {'type': 'memory_proposal', 'memory': mem},
      ];
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(find.text('REMEMBER THIS?'), findsOneWidget);
    expect(find.text(mem['text']), findsOneWidget);
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/approve')),
      isEmpty,
    );

    await tester.tap(find.text('Yes, remember'));
    await settle(tester, 2000);
    expect(
      backend.requests.where(
        (r) => r.url.path.endsWith('/memories/p1/approve'),
      ),
      hasLength(1),
    );
    expect(find.text('Saved to your memories'), findsOneWidget);
  });

  testWidgets('No thanks on "Remember this?" deletes the question', (
    tester,
  ) async {
    final mem = Map<String, dynamic>.of(
      (askToRemember['memory']! as Map).cast(),
    );
    final backend = FakeBackend()
      ..memories.add(mem)
      ..replyCards = [
        {'type': 'memory_proposal', 'memory': mem},
      ];
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    await tester.tap(find.text('No thanks'));
    await settle(tester, 2000);
    expect(
      backend.requests.where(
        (r) => r.method == 'DELETE' && r.url.path.endsWith('/memories/p1'),
      ),
      hasLength(1),
    );
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/approve')),
      isEmpty,
    );
    expect(find.text('Yes, remember'), findsNothing);
  });

  testWidgets('an older "Remembered" card can still be undone', (tester) async {
    final backend = FakeBackend()
      ..lookup = 'searching'
      ..replyCards = [
        {
          'type': 'memory_saved',
          'memory': {
            'id': 'm9',
            'text': 'likes witty mysteries',
            'category': 'MOVIES',
            'status': 'APPROVED',
          },
        },
      ];
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(find.text(backend.replyText), findsOneWidget);
    expect(find.textContaining('One moment.'), findsNothing);
    expect(find.text('Remembered: likes witty mysteries'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(
      backend.requests.where(
        (r) => r.method == 'DELETE' && r.url.path.endsWith('/memories/m9'),
      ),
      hasLength(1),
    );
    expect(find.text('Forgotten'), findsOneWidget);
  });

  testWidgets('the header plays the scene that fits the chat', (tester) async {
    final backend = FakeBackend();
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Pick a book'));
    await settle(tester, 5000);
    expect(find.bySemanticsLabel('Chingu reading a book'), findsOneWidget);
  });

  testWidgets('a suggestion can be tapped to ask about it', (tester) async {
    final backend = FakeBackend()..suggestions.add(dune);
    await pumpApp(tester, backend, route: AppRoutes.chat);

    expect(find.text('Dune: Part Three'), findsOneWidget);
    expect(find.text('FILM · FRI 18 DEC'), findsOneWidget);
    await tester.tap(find.text('Dune: Part Three'));
    await settle(tester, 5000);
    expect(_sent(backend)['content'], dune['prompt']);
    expect(find.text('You like science fiction.'), findsNothing);
  });

  testWidgets('no calendar token is sent until the user connects it', (
    tester,
  ) async {
    final backend = FakeBackend();
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);
    expect(_sent(backend).containsKey('calendarToken'), isFalse);
  });

  testWidgets('saying no at Google leaves the calendar disconnected', (
    tester,
  ) async {
    final google = FakeGoogle()..willAllow = false;
    await pumpApp(
      tester,
      FakeBackend(),
      route: AppRoutes.memories,
      google: google,
    );
    await tester.ensureVisible(find.text('Connect').first);
    await tester.tap(find.text('Connect').first);
    await settle(tester);
    expect(find.text('Connect'), findsOneWidget);

    google.willAllow = true;
    await tester.tap(find.text('Connect').first);
    await settle(tester);
    expect(find.text('Disconnect'), findsOneWidget);
  });

  testWidgets('an added event can be undone with the calendar connected', (
    tester,
  ) async {
    final backend = FakeBackend()..replyCards = [dinner];
    await pumpApp(
      tester,
      backend,
      route: AppRoutes.chat,
      google: FakeGoogle()..allowed = true,
    );
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(_sent(backend)['calendarToken'], 'cal-1');
    expect(find.text('Dinner with Mom'), findsOneWidget);
    expect(
      find.text('Sat 19 Dec, 7:00 PM – 9:00 PM\nAminia, Kolkata'),
      findsOneWidget,
    );

    await tester.tap(find.text('Undo'));
    await settle(tester);
    final undo = backend.requests.singleWhere(
      (r) => r.url.path.endsWith('/calendar/events/e1/undo'),
    );
    expect(jsonDecode(undo.body), {'calendarToken': 'cal-1'});
    expect(find.text('REMOVED FROM YOUR CALENDAR'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a proposed event is added only after Add', (tester) async {
    final backend = FakeBackend()..replyCards = [dinnerProposal];
    await pumpApp(
      tester,
      backend,
      route: AppRoutes.chat,
      google: FakeGoogle()..allowed = true,
    );
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(find.text('ADD TO YOUR CALENDAR?'), findsOneWidget);
    expect(
      backend.requests.where((r) => r.url.path.contains('/calendar/')),
      isEmpty,
    );

    await tester.tap(find.text('Add to calendar'));
    await settle(tester);
    final confirm = backend.requests.singleWhere(
      (r) => r.url.path.endsWith('/calendar/proposals/cp1/confirm'),
    );
    expect(jsonDecode(confirm.body), {'calendarToken': 'cal-1'});
    expect(find.text('IN YOUR CALENDAR'), findsOneWidget);
  });

  testWidgets('Not now on a proposed event adds nothing', (tester) async {
    final backend = FakeBackend()..replyCards = [dinnerProposal];
    await pumpApp(
      tester,
      backend,
      route: AppRoutes.chat,
      google: FakeGoogle()..allowed = true,
    );
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    await tester.tap(find.text('Not now'));
    await settle(tester);
    expect(
      backend.requests.where(
        (r) =>
            r.method == 'DELETE' &&
            r.url.path.endsWith('/calendar/proposals/cp1'),
      ),
      hasLength(1),
    );
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/confirm')),
      isEmpty,
    );
    expect(find.text('Okay, I didn’t add it.'), findsOneWidget);
  });

  testWidgets('memory can be paused from Settings', (tester) async {
    final backend = FakeBackend();
    await pumpApp(tester, backend, route: AppRoutes.settings);
    expect(find.text('Pause memory'), findsOneWidget);

    await tester.tap(find.text('Pause memory'));
    await settle(tester);
    final put = backend.requests.singleWhere(
      (r) => r.method == 'PUT' && r.url.path.endsWith('/me/memory-settings'),
    );
    expect(jsonDecode(put.body), {'paused': true});
    expect(backend.memoryPaused, isTrue);
    expect(find.textContaining('Saved memories stay'), findsOneWidget);
  });

  testWidgets('tapping the mic fills the box to check, then send', (
    tester,
  ) async {
    final backend = FakeBackend();
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.bySemanticsLabel('Speak to Chingu'));
    await settle(tester);
    expect(find.text('find me a quiet cafe'), findsOneWidget);
    expect(find.bySemanticsLabel('Stop listening'), findsOneWidget);
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/stream')),
      isEmpty,
    );

    await tester.tap(find.bySemanticsLabel('Stop listening'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Send message'));
    await settle(tester, 5000);
    expect(_sent(backend)['content'], 'find me a quiet cafe');
  });

  testWidgets('the city can be looked up once and saved', (tester) async {
    final backend = FakeBackend();
    await pumpApp(tester, backend, route: AppRoutes.settings);
    await tester.tap(find.text('Your city'));
    await settle(tester);
    await tester.tap(find.text('Use my location once'));
    await settle(tester);
    expect(find.text('Hyderabad'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await settle(tester);
    final put = backend.requests.singleWhere(
      (r) => r.method == 'PUT' && r.url.path.endsWith('/me/place'),
    );
    expect(jsonDecode(put.body), {'city': 'Hyderabad'});
    expect(backend.city, 'Hyderabad');
  });

  testWidgets('a reminder is scheduled only after Set reminder', (
    tester,
  ) async {
    final reminders = FakeReminders();
    final backend = FakeBackend()..replyCards = [walkReminder];
    await pumpApp(tester, backend, route: AppRoutes.chat, reminders: reminders);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(find.text('REMIND YOU?'), findsOneWidget);
    expect(reminders.scheduled, isEmpty);
    await tester.tap(find.text('Set reminder'));
    await settle(tester);
    expect(
      backend.requests.where(
        (r) => r.url.path.endsWith('/reminders/r1/confirm'),
      ),
      hasLength(1),
    );
    expect(reminders.scheduled.keys, ['r1']);
    expect(find.text('REMINDER SET'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(reminders.scheduled, isEmpty);
    expect(find.text('No reminder.'), findsOneWidget);
  });

  testWidgets('no notifications permission means no reminder', (tester) async {
    final reminders = FakeReminders()..allowed = false;
    final backend = FakeBackend()..replyCards = [walkReminder];
    await pumpApp(tester, backend, route: AppRoutes.chat, reminders: reminders);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);
    await tester.tap(find.text('Set reminder'));
    await settle(tester);
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/confirm')),
      isEmpty,
    );
    expect(find.textContaining('Turn on notifications'), findsOneWidget);
  });

  testWidgets('an Outlook event is confirmed with the Outlook token', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..replyCards = [
        {
          'type': 'calendar_proposal',
          'event': {
            ...dinnerProposal['event']! as Map<String, dynamic>,
            'provider': 'OUTLOOK',
          },
        },
      ];
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);
    await tester.tap(find.text('Add to calendar'));
    await settle(tester);
    // Outlook isn't set up in tests, so the app explains instead of sending.
    expect(
      backend.requests.where((r) => r.url.path.endsWith('/confirm')),
      isEmpty,
    );
    expect(find.textContaining('Outlook'), findsWidgets);
  });

  testWidgets('movie options show Details and can be picked', (tester) async {
    final backend = FakeBackend()..replyCards = [movieOptions];
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(find.text('See How They Run'), findsOneWidget);
    expect(find.text('Knives Out'), findsOneWidget);
    await tester.tap(find.text('Details').first);
    await settle(tester);
    expect(find.text('2022 · 1 h 38 min · PG-13'), findsOneWidget);
    expect(find.text('Where: Disney+ Hotstar'), findsOneWidget);
    await tester.tap(find.text('Pick this one'));
    await settle(tester, 5000);
    final sent = backend.requests
        .where((r) => r.url.path.endsWith('/messages/stream'))
        .map((r) => (jsonDecode(r.body) as Map)['content'])
        .toList();
    expect(sent.last, 'Let’s go with See How They Run.');
  });

  testWidgets('a dinner idea becomes a grocery list handed to an app', (
    tester,
  ) async {
    final backend = FakeBackend()..replyCards = [thaiRecipe];
    await pumpApp(tester, backend, route: AppRoutes.chat);
    await tester.tap(find.text('Plan dinner'));
    await settle(tester, 5000);

    expect(find.text('Thai basil chicken bowl'), findsOneWidget);
    await tester.tap(find.text('Make a grocery list'));
    await settle(tester);
    expect(find.text('Eggs · 2'), findsOneWidget);
    await tester.ensureVisible(find.text('Eggs · 2'));
    await settle(tester);
    await tester.tap(find.text('Eggs · 2')); // already have eggs
    await settle(tester);
    await tester.ensureVisible(find.textContaining('App handoff only'));
    await settle(tester);
    await tester.tap(find.text('Zepto'));
    await settle(tester);

    expect(find.text('ZEPTO HANDOFF'), findsOneWidget);
    expect(find.text('Eggs · 2'), findsNothing);
    expect(find.text('Open Zepto to review'), findsOneWidget);
    expect(find.textContaining('place the order in Zepto'), findsOneWidget);
    // Nothing is ordered through Chingu.
    expect(
      backend.requests.where((r) => r.url.path.contains('order')),
      isEmpty,
    );
  });

  testWidgets('a 401 refreshes once and retries', (tester) async {
    final backend = FakeBackend()..expireAccessOnce = true;
    await pumpApp(tester, backend, route: AppRoutes.chat);
    expect(backend.refreshCalls, 1);
    final retried = backend.requests
        .where((r) => r.url.path.endsWith('/chingu/conversations'))
        .toList();
    expect(retried.length, 2);
    expect(retried.last.headers['Authorization'], 'Bearer a2');
    expect(find.text('Find a film'), findsOneWidget);
  });
}
