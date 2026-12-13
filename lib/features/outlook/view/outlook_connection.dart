import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../common/widgets/cards.dart';
import '../../../core/di/di.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../auth/store/auth_store.dart';
import '../store/outlook_store.dart';

/// Outlook calendar with its state and one button: Connect or Disconnect.
class OutlookConnection extends StatefulWidget {
  const OutlookConnection({super.key});

  @override
  State<OutlookConnection> createState() => _OutlookConnectionState();
}

class _OutlookConnectionState extends State<OutlookConnection> {
  final store = getIt<OutlookStore>();

  @override
  void initState() {
    super.initState();
    final user = getIt<AuthStore>().user;
    if (user != null) store.load(user.id);
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (_) => Row(
      children: [
        const ProviderMark.outlook(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Outlook calendar', style: AppText.cardTitle),
              const SizedBox(height: 4),
              Text(
                store.error ??
                    (store.connected
                        ? 'Connected. I see only when you’re busy, and I ask before adding anything.'
                        : 'Work or personal Microsoft accounts. Busy times only, never what.'),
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
