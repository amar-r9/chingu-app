import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../common/widgets/cards.dart';
import '../../../core/di/di.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../store/calendar_store.dart';

/// Google Calendar with its state and one button: Connect or Disconnect.
class CalendarConnection extends StatelessWidget {
  const CalendarConnection({super.key});

  @override
  Widget build(BuildContext context) {
    final store = getIt<CalendarStore>();
    return Observer(
      builder: (_) => Row(
        children: [
          const ProviderMark.calendar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Google Calendar', style: AppText.cardTitle),
                const SizedBox(height: 4),
                Text(
                  store.error ??
                      (store.connected
                          ? 'Connected. I see only when you’re busy, and I ask before adding anything.'
                          : 'I see only when you’re busy, never what. I’ll ask before adding anything.'),
                  style: AppText.cardDescription.copyWith(
                    color: store.error == null ? null : AppColors.crimson,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: store.busy
                ? null
                : (store.connected ? store.disconnect : store.connect),
            child: Text(
              store.connected ? 'Disconnect' : 'Connect',
              style: AppText.button.copyWith(
                color: store.connected
                    ? AppColors.secondaryText
                    : AppColors.crimson,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
