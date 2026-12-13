import 'package:flutter/material.dart';

import '../../../common/widgets/cards.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../calendar/data/calendar_models.dart';
import '../../memories/data/memory_models.dart';
import '../../reminders/data/reminder_models.dart';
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
                  child: ChoicePill(
                    label: 'Yes, remember',
                    primary: true,
                    onTap: onYes,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoicePill(label: 'No thanks', onTap: onNo),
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

/// One of the two answers on a question card.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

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

/// "Add to your calendar?": nothing is written to Google Calendar until the
/// user taps Add.
class CalendarProposalCard extends StatelessWidget {
  const CalendarProposalCard({
    super.key,
    required this.event,
    required this.state,
    required this.onAdd,
    required this.onNo,
  });

  final CalendarEvent event;
  final ProposalState state;
  final VoidCallback onAdd;
  final VoidCallback onNo;

  @override
  Widget build(BuildContext context) {
    return ChinguCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ADD TO YOUR CALENDAR?', style: AppText.eyebrow),
          const SizedBox(height: 8),
          Text(event.title, style: AppText.cardTitle),
          const SizedBox(height: 4),
          Text(
            [event.when, ?event.location].join('\n'),
            style: AppText.cardDescription.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 12),
          switch (state) {
            ProposalState.pending => Row(
              children: [
                Expanded(
                  child: ChoicePill(
                    label: 'Add to calendar',
                    primary: true,
                    onTap: onAdd,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoicePill(label: 'Not now', onTap: onNo),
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
            ProposalState.saved => _line(
              Icons.check_circle_rounded,
              'Added to your calendar',
            ),
            ProposalState.dismissed => _line(
              Icons.do_not_disturb_on_outlined,
              'Okay, I didn’t add it.',
            ),
            ProposalState.expired => _line(
              Icons.schedule_rounded,
              'This suggestion has expired.',
            ),
          },
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) => SizedBox(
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

/// "Remind you?": nothing is scheduled until the user taps Set reminder. A set
/// reminder can be cancelled.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    required this.state,
    required this.onSet,
    required this.onDrop,
  });

  final Reminder reminder;
  final ProposalState state;
  final VoidCallback onSet;
  final VoidCallback onDrop;

  @override
  Widget build(BuildContext context) {
    return ChinguCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state == ProposalState.saved ? 'REMINDER SET' : 'REMIND YOU?',
            style: AppText.eyebrow,
          ),
          const SizedBox(height: 8),
          Text(reminder.text, style: AppText.cardTitle),
          const SizedBox(height: 4),
          Text(
            reminder.when,
            style: AppText.cardDescription.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 12),
          switch (state) {
            ProposalState.pending => Row(
              children: [
                Expanded(
                  child: ChoicePill(
                    label: 'Set reminder',
                    primary: true,
                    onTap: onSet,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoicePill(label: 'Not now', onTap: onDrop),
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
            ProposalState.saved => Row(
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  size: 18,
                  color: AppColors.crimson,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'I’ll remind you on this phone.',
                    style: AppText.cardDescription,
                  ),
                ),
                TextButton(
                  onPressed: onDrop,
                  child: Text(
                    'Cancel',
                    style: AppText.button.copyWith(
                      fontSize: 14,
                      color: AppColors.crimson,
                    ),
                  ),
                ),
              ],
            ),
            ProposalState.dismissed => _note(
              Icons.notifications_off_outlined,
              'No reminder.',
            ),
            ProposalState.expired => _note(
              Icons.schedule_rounded,
              'This time has passed.',
            ),
          },
        ],
      ),
    );
  }

  Widget _note(IconData icon, String text) => SizedBox(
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
