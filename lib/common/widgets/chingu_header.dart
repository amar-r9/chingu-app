import 'package:flutter/material.dart';

import '../../core/animation/chingu_animation.dart';
import '../../core/animation/chingu_sprite.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

/// Centered Chingu in a fixed 72x72 frame, the name, and a short status.
/// Only the character and status change with activity; nothing else moves.
class ChinguHeader extends StatelessWidget {
  const ChinguHeader({
    super.key,
    required this.animation,
    this.status = 'Here with you',
    this.onAnimationDone,
    this.animationRun = 0,
    this.leading,
    this.trailing,
  });

  final ChinguAnimation animation;
  final String status;
  final VoidCallback? onAnimationDone;

  /// Bump to replay a one-shot animation that is already showing.
  final int animationRun;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: ChinguSprite(
                  key: ValueKey('${animation.name}-$animationRun'),
                  animation: animation,
                  size: 72,
                  onComplete: onAnimationDone,
                ),
              ),
              const SizedBox(height: 8),
              Text('Chingu', style: AppText.title, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  status,
                  key: ValueKey(status),
                  style: AppText.meta,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.border,
                ),
              ),
            ],
          ),
          if (leading != null) Positioned(left: 8, top: 0, child: leading!),
          if (trailing != null) Positioned(right: 8, top: 0, child: trailing!),
        ],
      ),
    );
  }
}
