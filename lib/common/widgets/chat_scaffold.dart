import 'package:flutter/material.dart';

import '../../core/animation/chingu_animation.dart';
import '../../core/theme/app_colors.dart';
import 'chingu_header.dart';
import 'composer.dart';
import 'today_pill.dart';

/// The shared chat layout: header anchored to the top safe area, composer
/// pinned above the bottom safe area / keyboard, and a scrolling middle.
class ChatScaffold extends StatelessWidget {
  const ChatScaffold({
    super.key,
    required this.animation,
    required this.children,
    this.status = 'Here with you',
    this.onAnimationDone,
    this.animationRun = 0,
    this.onSend,
    this.composerEnabled = true,
    this.headerLeading,
    this.headerTrailing,
    this.scrollController,
    this.showTodayPill = true,
    this.onAttach,
  });

  final ChinguAnimation animation;
  final String status;
  final VoidCallback? onAnimationDone;
  final int animationRun;
  final List<Widget> children;
  final ValueChanged<String>? onSend;
  final bool composerEnabled;
  final Widget? headerLeading;
  final Widget? headerTrailing;
  final ScrollController? scrollController;
  final bool showTodayPill;
  final VoidCallback? onAttach;

  @override
  Widget build(BuildContext context) {
    final items = [
      if (showTodayPill) const Center(child: TodayPill()),
      if (showTodayPill) const SizedBox(height: 12),
      ...children,
    ];
    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ChinguHeader(
              animation: animation,
              status: status,
              onAnimationDone: onAnimationDone,
              animationRun: animationRun,
              leading: headerLeading,
              trailing: headerTrailing,
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: items,
              ),
            ),
            Composer(
              onSend: onSend,
              enabled: composerEnabled,
              onAttach: onAttach,
            ),
          ],
        ),
      ),
    );
  }
}
