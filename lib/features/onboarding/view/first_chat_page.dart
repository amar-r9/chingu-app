import 'package:flutter/material.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/cards.dart';
import '../../../common/widgets/chat_scaffold.dart';
import '../../../core/animation/chingu_animation.dart';
import '../../../core/di/di.dart';
import '../store/onboarding_store.dart';
import 'onboarding_nav.dart';

class _Starter {
  const _Starter(
    this.label,
    this.image,
    this.semantics,
    this.message,
    this.phrase,
  );
  final String label;
  final String image;
  final String semantics;
  final String message;
  final String phrase;
}

const _starters = {
  'Movies': _Starter(
    'Movie night',
    'assets/images/cinema.png',
    'Movie night: start movie discovery',
    'Let’s find a movie for tonight.',
    'movies',
  ),
  'Books': _Starter(
    'Next read',
    'assets/images/reading.png',
    'Next read: start book discovery',
    'Help me pick my next read.',
    'books',
  ),
  'Gardening': _Starter(
    'Herb check',
    'assets/images/balcony_herbs.png',
    'Herb check: start gardening chat',
    'Can we check in on my balcony herbs?',
    'balcony herbs',
  ),
  'Food': _Starter(
    'Dinner idea',
    'assets/images/thai_food.png',
    'Dinner idea: start planning a meal',
    'Help me plan dinner tonight.',
    'good food',
  ),
  'Walks': _Starter(
    'Evening walk',
    'assets/images/evening_walk.png',
    'Evening walk: plan an easy walk',
    'Let’s plan an easy evening walk.',
    'evening walks',
  ),
  'Music': _Starter(
    'Cook & listen',
    'assets/images/groceries.png',
    'Cook and listen: music while cooking',
    'Suggest some music for cooking tonight.',
    'music',
  ),
};

/// Screen 04: first personalized invitation with three image cards.
class FirstChatPage extends StatelessWidget {
  const FirstChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final picks = getIt<OnboardingStore>().selected.toList();

    final message = picks.isEmpty
        ? 'We can start anywhere—find something to watch, choose a good read, plan a meal, or just chat.'
        : '${_sentence(picks.map((p) => _starters[p]!.phrase).toList())}—such a good mix. What sounds fun right now?';

    // Cards for the user's picks first, then the defaults from the design.
    final order = [...picks, 'Movies', 'Books', 'Gardening', 'Food', 'Walks'];
    final cards = <_Starter>[];
    for (final key in order) {
      final s = _starters[key]!;
      if (!cards.contains(s)) cards.add(s);
      if (cards.length == 3) break;
    }

    return ChatScaffold(
      animation: ChinguAnimation.idleBlink,
      onSend: (text) => finishOnboarding(context, message: text),
      children: [
        AssistantBubble(message),
        const SizedBox(height: 28),
        const HintText('Pick one and we’ll start there.'),
        gap8,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: MediaCard(
                  image: cards[i].image,
                  label: cards[i].label,
                  semanticsLabel: cards[i].semantics,
                  onTap: () =>
                      finishOnboarding(context, message: cards[i].message),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 28),
        const HintText('Or just tell me what you’re in the mood for.'),
      ],
    );
  }

  static String _sentence(List<String> parts) {
    final p = parts.take(3).toList();
    final s = switch (p.length) {
      1 => p[0],
      2 => '${p[0]} and ${p[1]}',
      _ => '${p[0]}, ${p[1]}, and ${p[2]}',
    };
    return s[0].toUpperCase() + s.substring(1);
  }
}
