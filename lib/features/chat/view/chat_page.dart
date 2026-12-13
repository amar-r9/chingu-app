import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/chat_scaffold.dart';
import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../auth/store/auth_store.dart';
import '../../calendar/store/calendar_store.dart';
import '../../outlook/store/outlook_store.dart';
import '../data/chat_models.dart';
import '../store/chat_store.dart';
import 'action_cards.dart';
import 'chat_menu.dart';
import 'memory_proposal_card.dart';
import '../../picks/view/movie_options.dart';
import '../../picks/view/recipe_card.dart';
import 'typing_bubble.dart';

/// Screen 05 (chat home) and the live conversation with Chingu.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final store = getIt<ChatStore>();
  final _scroll = ScrollController();
  int _lastCount = -1;
  int _lastLen = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the newest message in view as messages arrive or text types out,
  /// unless the user scrolled up to read.
  void _followBottom() {
    final count = store.messages.length + (store.streaming ? 1 : 0);
    final len = store.visibleReply.length;
    final grew = count != _lastCount;
    if (!grew && len == _lastLen) return;
    _lastCount = count;
    _lastLen = len;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final pos = _scroll.position;
      final nearBottom = pos.maxScrollExtent - pos.pixels < 160;
      if (grew) {
        _scroll.animateTo(
          pos.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else if (nearBottom) {
        _scroll.jumpTo(pos.maxScrollExtent);
      }
    });
  }

  static const _starters = {
    'Find a film': 'Help me find a film for tonight.',
    'Plan dinner': 'Help me plan dinner tonight.',
    'Pick a book': 'Help me pick a good book.',
    'Just chat': 'Hey Chingu, I just feel like chatting.',
  };

  @override
  void initState() {
    super.initState();
    final user = getIt<AuthStore>().user;
    if (user != null) {
      getIt<CalendarStore>().load(user.id);
      getIt<OutlookStore>().load(user.id);
    }
    store.init();
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final children = <Widget>[];

        if (store.loading && !store.initialized) {
          children.add(
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.crimson,
                  strokeWidth: 2.4,
                ),
              ),
            ),
          );
        } else if (store.loadError != null && !store.initialized) {
          children.addAll([
            AssistantBubble(
              'I can’t reach my notes right now. ${store.loadError}',
            ),
            gap16,
            SecondaryButton(label: 'Try again', onPressed: store.init),
          ]);
        } else if (store.isEmpty) {
          children.addAll(_home());
        } else {
          children.addAll(_conversation());
        }

        if (store.notice != null) children.addAll([gap12, _notice()]);
        _followBottom();

        return ChatScaffold(
          animation: store.character,
          status: store.statusText,
          onAnimationDone: store.onAnimationDone,
          scrollController: _scroll,
          onSend: store.initialized ? store.send : null,
          composerEnabled: !store.streaming,
          onAttach: () => showChatMenu(context, fromAttach: true),
          headerTrailing: IconButton(
            tooltip: 'Menu',
            onPressed: () => showChatMenu(context),
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.secondaryText,
            ),
          ),
          children: children,
        );
      },
    );
  }

  List<Widget> _home() {
    final name = getIt<AuthStore>().user?.firstName;
    return [
      AssistantBubble(
        'Hey${name == null ? '' : ' $name'}, good to see you. What would make tonight feel good?',
      ),
      ..._suggestions(),
      const SizedBox(height: 32),
      const Eyebrow('A few easy starts'),
      TileGrid(
        children: [
          for (final e in _starters.entries)
            ChoiceTile(
              label: e.key,
              center: true,
              onTap: () => store.send(e.value),
            ),
        ],
      ),
      const SizedBox(height: 28),
      const HintText('You can start anywhere and change direction anytime.'),
    ];
  }

  List<Widget> _suggestions() => [
    if (store.suggestions.isNotEmpty) ...[
      const SizedBox(height: 28),
      const Eyebrow('Coming up for you'),
      for (final s in store.suggestions) ...[
        SuggestionCard(item: s, onTap: () => store.send(s.prompt)),
        gap8,
      ],
    ],
  ];

  List<Widget> _conversation() {
    final out = <Widget>[];
    for (final m in store.messages) {
      if (out.isNotEmpty) out.add(gap12);
      out.add(
        m.isUser
            ? UserBubble(
                m.content,
                failed: m.failed,
                onRetry: () => store.retry(m),
              )
            : AssistantBubble(m.content),
      );
      out.addAll(_cards(m.cards));
    }
    if (store.streaming) {
      out.add(gap12);
      out.add(
        store.visibleReply.isEmpty
            ? const TypingBubble()
            : AssistantBubble(store.visibleReply),
      );
      out.addAll(_cards(store.streamingCards));
    } else {
      out.addAll(_suggestions());
    }
    return out;
  }

  List<Widget> _cards(List<ChatCard> cards) => [
    for (final c in cards)
      if (c.isMemoryProposal) ...[
        gap12,
        MemoryProposalCard(
          memory: c.memory!,
          state: store.proposals[c.memory!.id] ?? ProposalState.pending,
          onYes: () => store.approve(c.memory!),
          onNo: () => store.decline(c.memory!),
        ),
      ] else if (c.isMovieOptions) ...[
        gap12,
        MovieOptions(
          movies: c.movies,
          onPick: (m) => store.send('Let’s go with ${m.title}.'),
        ),
      ] else if (c.isRecipe) ...[
        gap12,
        RecipeCard(
          key: ValueKey('recipe-${c.recipe!.id}'),
          recipe: c.recipe!,
          onAnother: () => store.send('Another dinner idea, please.'),
        ),
      ] else if (c.isReminder) ...[
        gap12,
        ReminderCard(
          reminder: c.reminder!,
          state: store.reminderStates[c.reminder!.id] ?? ProposalState.pending,
          onSet: () => store.setReminder(c.reminder!),
          onDrop: () => store.dropReminder(c.reminder!),
        ),
      ] else if (c.isCalendarProposal) ...[
        gap12,
        if (store.added[c.event!.id] case final ev?)
          CalendarEventCard(
            event: store.events[ev.id] ?? ev,
            busy: store.removing.contains(ev.id),
            onUndo: () => store.undoEvent(ev),
          )
        else
          CalendarProposalCard(
            event: c.event!,
            state: store.eventProposals[c.event!.id] ?? ProposalState.pending,
            onAdd: () => store.confirmEvent(c.event!),
            onNo: () => store.declineEvent(c.event!),
          ),
      ] else if (c.isRemembered) ...[
        gap8,
        RememberedCard(
          memory: c.memory!,
          undone: store.forgotten.contains(c.memory!.id),
          onUndo: () => store.undoMemory(c.memory!),
        ),
      ] else if (c.isCalendarEvent) ...[
        gap12,
        CalendarEventCard(
          event: store.events[c.event!.id] ?? c.event!,
          busy: store.removing.contains(c.event!.id),
          onUndo: () => store.undoEvent(c.event!),
        ),
      ],
  ];

  Widget _notice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.crimson,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(store.notice!, style: AppText.body)),
              InkWell(
                onTap: store.clearNotice,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          if (store.memoryFull)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(AppRoutes.memories),
                child: Text(
                  'Open memories',
                  style: AppText.button.copyWith(color: AppColors.crimson),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
