import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import 'preview_screen_page.dart';

/// Screens 06-15 need features that are not in phase 0 (movie lookups,
/// calendar, grocery handoff). They are built here with sample content.
class PreviewListPage extends StatelessWidget {
  const PreviewListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        title: Text('Upcoming screens', style: AppText.title),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              'Sample content only. Nothing here connects to a service, books, or orders anything.',
              style: AppText.cardDescription.copyWith(fontSize: 14),
            ),
          ),
          for (final s in previewScreens)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: CircleAvatar(
                backgroundColor: AppColors.userBubble,
                child: Text(
                  s.id,
                  style: AppText.meta.copyWith(color: AppColors.crimson),
                ),
              ),
              title: Text(s.title, style: AppText.body.copyWith(fontSize: 16)),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.secondaryText,
              ),
              onTap: () => context.push(AppRoutes.previewScreen(s.id)),
            ),
        ],
      ),
    );
  }
}
