import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';

/// Header back button; falls back to the chat when there is nothing to pop.
class ChinguBackButton extends StatelessWidget {
  const ChinguBackButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Back',
    icon: const Icon(
      Icons.arrow_back_ios_new_rounded,
      size: 20,
      color: AppColors.secondaryText,
    ),
    onPressed: () =>
        context.canPop() ? context.pop() : context.go(AppRoutes.chat),
  );
}
