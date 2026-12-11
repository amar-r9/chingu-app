import 'dart:convert';

import 'package:chingu/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_backend.dart';
import 'helpers/harness.dart';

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

      expect(find.textContaining('Hey, I’m Chingu'), findsOneWidget);
      await tester.tap(find.text('Movies'));
      await settle(tester);

      expect(
        find.text('Movies—great start. What else are you into?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Books'));
      await settle(tester);
      expect(find.text('Continue · 2 picked'), findsOneWidget);
      await tester.tap(find.text('Continue · 2 picked'));
      await settle(tester);

      // Screen 03: toggle starts off.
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
      final stream = backend.requests.firstWhere(
        (r) => r.url.path.endsWith('/messages/stream'),
      );
      final body = jsonDecode(stream.body) as Map<String, dynamic>;
      expect(body['content'], 'Let’s find a movie for tonight.');
      expect(body['sessionInterests'], ['Movies', 'Books']);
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
        {'text': 'Books', 'category': 'BOOKS', 'source': 'ONBOARDING'},
      ],
    });
    expect(find.textContaining('such a good mix'), findsOneWidget);
  });

  testWidgets('chat streams a reply and saves a memory only after Yes', (
    tester,
  ) async {
    final backend = FakeBackend()
      ..replyText = 'Want me to remember that you like witty mysteries?'
      ..memories.add({
        'id': 'p1',
        'text': 'Likes witty mysteries',
        'category': 'MOVIES',
        'status': 'PENDING',
      });
    backend.replyCard = {
      'type': 'memory_proposal',
      'memory': backend.memories.first,
    };
    await pumpApp(tester, backend, route: AppRoutes.chat);

    expect(find.text('A few easy starts'.toUpperCase()), findsOneWidget);
    await tester.tap(find.text('Find a film'));
    await settle(tester, 5000);

    expect(find.text('Help me find a film for tonight.'), findsOneWidget);
    expect(find.text(backend.replyText), findsOneWidget);
    expect(find.text('Likes witty mysteries'), findsOneWidget);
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
