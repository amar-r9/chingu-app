import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/text_format.dart';

/// Full-width, left-aligned assistant bubble. [secondary] is shown under the
/// main text in the secondary color (as in screen 01's prompt bubble).
class AssistantBubble extends StatelessWidget {
  const AssistantBubble(
    this.text, {
    super.key,
    this.secondary,
    this.trailingCursor = false,
  });

  final String text;
  final String? secondary;
  final bool trailingCursor;

  @override
  Widget build(BuildContext context) {
    final style = AppText.assistant;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.bubblePadding),
        decoration: BoxDecoration(
          color: AppColors.assistantBubble,
          borderRadius: BorderRadius.circular(AppSpacing.bubbleRadius),
        ),
        child: Text.rich(
          TextSpan(
            style: style,
            children: [
              ...linkSpans(
                simpleMarkdownSpans(text, style),
                style.copyWith(
                  color: AppColors.crimson,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.crimson,
                ),
                (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
              ),
              if (trailingCursor)
                const TextSpan(
                  text: ' ▍',
                  style: TextStyle(color: AppColors.crimson),
                ),
              if (secondary != null)
                TextSpan(
                  text: '\n$secondary',
                  style: style.copyWith(color: AppColors.secondaryText),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Right-aligned user bubble, hugging its text up to 85% of the width.
class UserBubble extends StatelessWidget {
  const UserBubble(this.text, {super.key, this.failed = false, this.onRetry});

  final String text;
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.bubblePadding),
              decoration: BoxDecoration(
                color: AppColors.userBubble,
                borderRadius: BorderRadius.circular(AppSpacing.bubbleRadius),
              ),
              child: Text(text, style: AppText.user),
            ),
          ),
        ),
        if (failed)
          Semantics(
            button: true,
            label: 'Message not sent. Tap to send again.',
            child: InkWell(
              onTap: onRetry,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: AppColors.crimson,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Not sent · Tap to retry',
                      style: AppText.meta.copyWith(color: AppColors.crimson),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Small grey helper line ("Tap an idea, or just say hi.").
class HintText extends StatelessWidget {
  const HintText(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      text,
      style: AppText.meta.copyWith(fontWeight: FontWeight.w400, fontSize: 13),
    ),
  );
}

/// Uppercase section label ("PICK A FEW").
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text.toUpperCase(), style: AppText.eyebrow),
  );
}

/// Vertical gap between chat items.
const gap12 = SizedBox(height: AppSpacing.messageGap);
const gap8 = SizedBox(height: 8);
const gap16 = SizedBox(height: 16);
const gap24 = SizedBox(height: 24);
