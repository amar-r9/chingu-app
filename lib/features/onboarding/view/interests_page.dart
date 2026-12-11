import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/chat_scaffold.dart';
import '../../../core/animation/chingu_animation.dart';
import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../store/onboarding_store.dart';
import 'onboarding_nav.dart';

/// Screen 02: pick a few interests. They are remembered on Continue.
class InterestsPage extends StatefulWidget {
  const InterestsPage({super.key, this.initialTopic});

  final String? initialTopic;

  @override
  State<InterestsPage> createState() => _InterestsPageState();
}

class _InterestsPageState extends State<InterestsPage> {
  final store = getIt<OnboardingStore>();
  var _animation = ChinguAnimation.idleBlink;
  var _run = 0;

  @override
  void initState() {
    super.initState();
    store.preselect(widget.initialTopic);
  }

  void _toggle(String topic) {
    final nowSelected = store.toggle(topic);
    if (nowSelected) {
      setState(() {
        _animation = ChinguAnimation.interestsSelected;
        _run++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.initialTopic;
    final prompt = first != null
        ? '$first—great start. What else are you into?'
        : 'What are you into lately? Pick as many as you like.';
    return ChatScaffold(
      animation: _animation,
      animationRun: _run,
      onAnimationDone: () {}, // hold the final friendly pose
      onSend: (text) => finishOnboarding(context, message: text),
      children: [
        AssistantBubble(prompt),
        const SizedBox(height: 28),
        const Eyebrow('Pick a few'),
        Semantics(
          label: 'Choose interests; multiple selections allowed',
          container: true,
          child: Observer(
            builder: (_) => TileGrid(
              children: [
                for (final t in OnboardingStoreBase.options)
                  ChoiceTile(
                    label: t,
                    selected: store.selected.contains(t),
                    onTap: () => _toggle(t),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const HintText(
          'I’ll remember these and what you tell me in our chats. You can see, change or delete it anytime.',
        ),
        const SizedBox(height: 16),
        Observer(
          builder: (_) {
            final n = store.selected.length;
            return PrimaryButton(
              label: n == 0 ? 'Continue' : 'Continue · $n picked',
              loading: store.saving,
              onPressed: n == 0
                  ? null
                  : () async {
                      await store.savePicks();
                      if (context.mounted) context.push(AppRoutes.firstChat);
                    },
            );
          },
        ),
        const SizedBox(height: 8),
        TextAction(
          label: 'Skip for now',
          onPressed: () {
            store.skipInterests();
            context.push(AppRoutes.firstChat);
          },
        ),
      ],
    );
  }
}
