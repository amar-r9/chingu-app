import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/chat_scaffold.dart';
import '../../../core/animation/chingu_animation.dart';
import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../store/onboarding_store.dart';
import 'onboarding_nav.dart';

/// Screen 01: Chingu waves once, introduces itself, offers starters.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  static const welcome =
      'Hey, I’m Chingu. Think of me as a friend for the little things—finding a film, planning dinner, or making room for what you enjoy.';

  @override
  Widget build(BuildContext context) {
    final onboarding = getIt<OnboardingStore>();
    return ChatScaffold(
      animation:
          ChinguAnimation.welcomeWave, // plays once, holds the last frame
      onSend: (text) => finishOnboarding(context, message: text),
      onAttach: () => _noAttachments(context),
      children: [
        const AssistantBubble(welcome),
        gap12,
        const AssistantBubble(
          'What have you been into lately?',
          secondary: 'We can start wherever you like.',
        ),
        const SizedBox(height: 40),
        const Eyebrow('Pick a place to start'),
        Semantics(
          label: 'Choose a conversation starter',
          container: true,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in const ['Movies', 'Books', 'Food'])
                QuickReplyChip(
                  label: t,
                  onTap: () {
                    onboarding.preselect(t);
                    context.push('${AppRoutes.interests}?topic=$t');
                  },
                ),
              QuickReplyChip(
                label: 'Anything',
                onTap: () => finishOnboarding(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const HintText('Tap an idea, or just say hi.'),
      ],
    );
  }
}

void _noAttachments(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Sharing photos is coming soon.')),
    );
}
