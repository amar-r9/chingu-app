import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/back_button.dart';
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
import '../../chat/store/chat_store.dart';
import '../data/memory_models.dart';
import '../store/memory_store.dart';

/// Screen 16: what the user asked Chingu to keep, and what's connected.
class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key});

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  final store = getIt<MemoryStore>();

  @override
  void initState() {
    super.initState();
    store.load();
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _edit(Memory m) async {
    final result = await showDialog<_EditResult>(
      context: context,
      builder: (_) => _EditMemoryDialog(memory: m),
    );
    if (result == null) return;
    try {
      if (result.forget) {
        await store.forget(m);
        _snack('Forgotten.');
      } else if (result.text != m.text) {
        await store.edit(m, result.text);
        _snack('Updated.');
      }
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChatScaffold(
      animation: ChinguAnimation.idleBlink,
      headerLeading: const ChinguBackButton(),
      onSend: (text) {
        getIt<ChatStore>().queue(text);
        context.go(AppRoutes.chat);
      },
      onAttach: () {},
      children: [
        const AssistantBubble(
          'Here’s what you asked me to keep and what’s connected. You can change or remove any of it.',
        ),
        const SizedBox(height: 14),
        ChinguCard(
          child: Observer(
            builder: (_) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MEMORIES · SAVED BY YOU', style: AppText.eyebrow),
                  const SizedBox(height: 10),
                  Text(
                    'For future suggestions',
                    style: AppText.cardTitle.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 4),
                  if (store.loading && !store.loaded)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.crimson,
                        ),
                      ),
                    )
                  else if (store.error != null && !store.loaded)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              store.error!,
                              style: AppText.cardDescription,
                            ),
                          ),
                          TextButton(
                            onPressed: store.load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  else if (store.memories.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Nothing saved yet. I only remember things you ask me to keep.',
                        style: AppText.cardDescription.copyWith(fontSize: 14),
                      ),
                    )
                  else
                    for (final m in store.memories)
                      InkWell(
                        onTap: () => _edit(m),
                        child: SizedBox(
                          height: 44,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  m.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body,
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: 'Edit ${m.text}',
                                excludeSemantics: true,
                                child: Text(
                                  'Edit',
                                  style: AppText.meta.copyWith(
                                    color: AppColors.crimson,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        ChinguCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CONNECTED APPS', style: AppText.eyebrow),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.ivory,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.link_off_rounded,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Nothing connected', style: AppText.cardTitle),
                        const SizedBox(height: 4),
                        Text(
                          'Calendar and grocery apps are coming later. No email or order history access.',
                          style: AppText.cardDescription,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Memory and access settings',
          height: 48,
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ],
    );
  }
}

class _EditResult {
  _EditResult.text(this.text) : forget = false;
  _EditResult.forget() : text = '', forget = true;
  final String text;
  final bool forget;
}

class _EditMemoryDialog extends StatefulWidget {
  const _EditMemoryDialog({required this.memory});
  final Memory memory;

  @override
  State<_EditMemoryDialog> createState() => _EditMemoryDialogState();
}

class _EditMemoryDialogState extends State<_EditMemoryDialog> {
  late final _c = TextEditingController(text: widget.memory.text);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      title: Text(
        'Edit memory',
        style: AppText.cardTitle.copyWith(fontSize: 18),
      ),
      content: TextField(
        controller: _c,
        maxLength: 300,
        minLines: 1,
        maxLines: 4,
        autofocus: true,
        decoration: const InputDecoration(
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.crimson),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, _EditResult.forget()),
          child: Text(
            'Forget this',
            style: AppText.button.copyWith(color: AppColors.crimson),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: AppText.button.copyWith(color: AppColors.secondaryText),
          ),
        ),
        TextButton(
          onPressed: () {
            final t = _c.text.trim();
            if (t.isEmpty) return;
            Navigator.pop(context, _EditResult.text(t));
          },
          child: Text(
            'Save',
            style: AppText.button.copyWith(color: AppColors.crimson),
          ),
        ),
      ],
    );
  }
}
