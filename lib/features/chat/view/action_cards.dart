import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/widgets/cards.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../calendar/data/calendar_models.dart';
import '../../memories/data/memory_models.dart';
import '../data/chat_models.dart';

Future<void> _open(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// "Remembered: likes witty mysteries", with an undo.
class RememberedCard extends StatelessWidget {
  const RememberedCard({
    super.key,
    required this.memory,
    required this.undone,
    required this.onUndo,
  });

  final Memory memory;
  final bool undone;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => ChinguCard(
    padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
    child: Row(
      children: [
        Icon(
          undone ? Icons.heart_broken_outlined : Icons.favorite_rounded,
          size: 16,
          color: undone ? AppColors.disabled : AppColors.crimson,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              undone ? 'Forgotten' : 'Remembered: ${memory.text}',
              style: AppText.cardDescription,
            ),
          ),
        ),
        if (!undone) _Action('Undo', onUndo, label: 'Forget ${memory.text}'),
      ],
    ),
  );
}

/// An event Chingu added to Google Calendar, with open and undo.
class CalendarEventCard extends StatelessWidget {
  const CalendarEventCard({
    super.key,
    required this.event,
    required this.busy,
    required this.onUndo,
  });

  final CalendarEvent event;
  final bool busy;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => ChinguCard(
    padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          event.removed ? 'REMOVED FROM YOUR CALENDAR' : 'IN YOUR CALENDAR',
          style: AppText.eyebrow,
        ),
        const SizedBox(height: 8),
        Text(
          event.title,
          style: AppText.cardTitle.copyWith(
            fontSize: 17,
            decoration: event.removed ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          [event.when, ?event.location].join('\n'),
          style: AppText.cardDescription.copyWith(fontSize: 14),
        ),
        if (event.removed)
          const SizedBox(height: 10)
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (event.link != null) _Action('Open', () => _open(event.link!)),
              _Action(
                busy ? 'Removing…' : 'Undo',
                busy ? null : onUndo,
                label: 'Remove ${event.title} from your calendar',
              ),
            ],
          ),
      ],
    ),
  );
}

/// Something real coming up that fits the user. Tapping it asks about it.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({super.key, required this.item, required this.onTap});

  final Suggestion item;
  final VoidCallback? onTap;

  static const _kinds = {
    'MOVIE': ('Film', Icons.local_movies_outlined),
    'SHOW': ('Show', Icons.live_tv_outlined),
    'SPORT': ('Match', Icons.sports_outlined),
    'EVENT': ('Event', Icons.confirmation_number_outlined),
    'BOOK': ('Next read', Icons.menu_book_outlined),
    'PLAYLIST': ('Playlist', Icons.queue_music_rounded),
  };

  String get _when {
    final at = item.startsAt?.toLocal();
    if (at != null) return DateFormat('EEE d MMM, h:mm a').format(at);
    final date = item.date;
    if (date == null) return '';
    final now = DateTime.now();
    return date.isBefore(DateTime(now.year, now.month, now.day))
        ? 'Out now'
        : DateFormat('EEE d MMM').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final (label, icon) =
        _kinds[item.kind] ?? ('Coming up', Icons.star_outline_rounded);
    return ChinguCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.crimson),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (_when.isEmpty ? label : '$label · $_when').toUpperCase(),
                  style: AppText.eyebrow,
                ),
                const SizedBox(height: 6),
                Text(item.title, style: AppText.cardTitle),
                const SizedBox(height: 4),
                Text(item.reason, style: AppText.cardDescription),
                if (item.source != null)
                  InkWell(
                    onTap: item.url == null ? null : () => _open(item.url!),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'From ${item.source}',
                        style: AppText.meta.copyWith(
                          decoration: item.url == null
                              ? null
                              : TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.text, this.onTap, {this.label});

  final String text;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text(
      text,
      semanticsLabel: label,
      style: AppText.button.copyWith(
        fontSize: 14,
        color: onTap == null ? AppColors.secondaryText : AppColors.crimson,
      ),
    ),
  );
}
