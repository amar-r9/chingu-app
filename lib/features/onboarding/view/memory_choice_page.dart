import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/cards.dart';
import '../../../common/widgets/chat_scaffold.dart';
import '../../../core/animation/chingu_animation.dart';
import '../../../core/di/di.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../store/onboarding_store.dart';
import 'onboarding_nav.dart';

/// Screen 03: optional, explicit consent to remember the picks. Toggle starts
/// off; nothing is saved unless the user turns it on and continues.
class MemoryChoicePage extends StatefulWidget {
  const MemoryChoicePage({super.key});

  @override
  State<MemoryChoicePage> createState() => _MemoryChoicePageState();
}

class _MemoryChoicePageState extends State<MemoryChoicePage> {
  final store = getIt<OnboardingStore>();

  /// Screen 03 opens with Chingu looking over the picks.
  var _animation = ChinguAnimation.summaryReview;

  Future<void> _continue() async {
    if (!store.remember) {
      context.push(AppRoutes.firstChat);
      return;
    }
    try {
      final saved = await store.continueWithChoice();
      if (!mounted) return;
      if (saved) {
        // Celebrate only after a successful save, then move on.
        setState(() => _animation = ChinguAnimation.memorySaved);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved. I’ll remember these interests.'),
          ),
        );
      } else {
        context.push(AppRoutes.firstChat);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChatScaffold(
      animation: _animation,
      onAnimationDone: () {
        if (!mounted) return;
        if (_animation == ChinguAnimation.memorySaved) {
          context.push(AppRoutes.firstChat);
        } else if (_animation == ChinguAnimation.summaryReview) {
          setState(() => _animation = ChinguAnimation.idleBlink);
        }
      },
      onSend: (text) => finishOnboarding(context, message: text),
      children: [
        const AssistantBubble(
          'Want me to remember these interests so future ideas feel more like you? It’s optional—you can edit or forget them.',
        ),
        const SizedBox(height: 20),
        ChinguCard(
          child: Observer(
            builder: (_) {
              final topics = store.selected.toList();
              final has = topics.isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('YOUR CHOICE', style: AppText.eyebrow),
                  const SizedBox(height: 14),
                  Text('Remember these interests?', style: AppText.cardTitle),
                  const SizedBox(height: 6),
                  Text(
                    has ? topics.join('  ·  ') : 'No interests selected yet',
                    style: AppText.body.copyWith(
                      color: AppColors.secondaryText,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 6),
                  MergeSemantics(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Remember my interests',
                            style: AppText.cardTitle.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          height: 44,
                          child: Semantics(
                            label: 'Remember my interests',
                            hint: has
                                ? 'Turn on to save only ${topics.join(', ')} for future suggestions.'
                                : 'Pick at least one interest first.',
                            child: Switch(
                              value: store.remember,
                              onChanged: has ? store.setRemember : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Only these topics. Change this anytime.',
                    style: AppText.meta.copyWith(fontWeight: FontWeight.w400),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        const HintText('No calendar, email, or account access needed.'),
        const SizedBox(height: 16),
        Observer(
          builder: (_) => PrimaryButton(
            label: 'Continue',
            loading: store.saving,
            onPressed: _animation == ChinguAnimation.memorySaved
                ? null
                : _continue,
          ),
        ),
        const SizedBox(height: 8),
        TextAction(
          label: 'Continue without remembering',
          onPressed: () {
            store.continueWithoutSaving();
            context.push(AppRoutes.firstChat);
          },
        ),
      ],
    );
  }
}
