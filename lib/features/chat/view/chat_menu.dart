import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../store/chat_store.dart';

/// The "+" and "•••" sheet: memories, new chat, settings. Photo sharing is
/// shown as coming later (not in phase 0).
Future<void> showChatMenu(BuildContext context, {bool fromAttach = false}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheet) {
      Widget item(
        IconData icon,
        String label,
        VoidCallback? onTap, {
        String? detail,
      }) => ListTile(
        minTileHeight: 52,
        enabled: onTap != null,
        leading: Icon(
          icon,
          color: onTap == null ? AppColors.disabled : AppColors.crimson,
        ),
        title: Text(label, style: AppText.body.copyWith(fontSize: 16)),
        subtitle: detail == null ? null : Text(detail, style: AppText.meta),
        onTap: onTap == null
            ? null
            : () {
                Navigator.of(sheet).pop();
                onTap();
              },
      );
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (fromAttach)
              item(
                Icons.photo_outlined,
                'Share a photo',
                null,
                detail: 'Coming soon',
              ),
            item(
              Icons.favorite_border_rounded,
              'What Chingu remembers',
              () => context.push(AppRoutes.memories),
            ),
            item(
              Icons.add_comment_outlined,
              'Start a new chat',
              () => getIt<ChatStore>().newChat(),
            ),
            item(
              Icons.tune_rounded,
              'Memory and access settings',
              () => context.push(AppRoutes.settings),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
