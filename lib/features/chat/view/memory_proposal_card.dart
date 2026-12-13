import 'package:flutter/material.dart';

import '../../../common/widgets/cards.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../memories/data/memory_models.dart';
import '../store/chat_store.dart';

/// Screen 08's consent step as a card: nothing is remembered until the user
/// taps "Yes, remember". Typing "yes" in the chat does not save it.
class MemoryProposalCard extends StatelessWidget {
  const MemoryProposalCard({
    super.key,
    required this.memory,
    required this.state,
    required this.onYes,
    required this.onNo,
  });

  final Memory memory;
  final ProposalState state;
  final VoidCallback onYes;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    return ChinguCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('REMEMBER THIS?', style: AppText.eyebrow),
          const SizedBox(height: 8),
          Text(memory.text, style: AppText.cardTitle),
          const SizedBox(height: 12),
          switch (state) {
            ProposalState.pending => Row(
              children: [
                Expanded(
                  child: _Pill(
                    label: 'Yes, remember',
                    primary: true,
                    onTap: onYes,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Pill(label: 'No thanks', onTap: onNo),
                ),
              ],
            ),
            ProposalState.saving => const SizedBox(
              height: 44,
              child: Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.crimson,
                  ),
                ),
              ),
            ),
            ProposalState.saved => _status(
              Icons.check_circle_rounded,
              'Saved to your memories',
            ),
            ProposalState.dismissed => _status(
              Icons.do_not_disturb_on_outlined,
              'Okay, I won’t remember that.',
            ),
            ProposalState.expired => _status(
              Icons.schedule_rounded,
              'This question has expired.',
            ),
          },
        ],
      ),
    );
  }

  Widget _status(IconData icon, String text) => SizedBox(
    height: 32,
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.crimson),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: AppText.cardDescription)),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.onTap, this.primary = false});

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? AppColors.crimson : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: primary
            ? BorderSide.none
            : const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              style: AppText.button.copyWith(
                color: primary ? Colors.white : AppColors.primaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
