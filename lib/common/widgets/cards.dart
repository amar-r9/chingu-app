import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import 'buttons.dart';

/// White card with the soft border used throughout the designs.
class ChinguCard extends StatelessWidget {
  const ChinguCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = AppSpacing.cardRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Screen 04: image tile with a label ("Movie night").
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.image,
    required this.label,
    required this.semanticsLabel,
    this.onTap,
  });

  final String image;
  final String label;
  final String semanticsLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: ChinguCard(
        padding: EdgeInsets.zero,
        radius: 16,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 112 / 96,
              child: Image.asset(image, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.cardTitle.copyWith(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bundled image, or a web image (falls back to [fallback] if it can't load).
Widget cardImage(String src, {String fallback = 'assets/images/cinema.png'}) =>
    src.startsWith('http')
    ? Image.network(
        src,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(fallback, fit: BoxFit.cover),
      )
    : Image.asset(src, fit: BoxFit.cover);

/// Screens 06/07: square image on the left, text and action on the right.
class SideImageCard extends StatelessWidget {
  const SideImageCard({
    super.key,
    required this.image,
    required this.title,
    required this.detail,
    this.extra,
    this.action,
    this.onAction,
    this.linkAction,
    this.onLink,
    this.imageSize = 128,
  });

  final String image;
  final String title;
  final String detail;
  final String? extra;
  final String? action;
  final VoidCallback? onAction;
  final String? linkAction;
  final VoidCallback? onLink;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    return ChinguCard(
      padding: const EdgeInsets.all(8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: imageSize * 0.82,
                height: imageSize,
                child: cardImage(image),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 4, bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.cardTitle.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detail,
                      style: AppText.cardDescription.copyWith(fontSize: 14),
                    ),
                    if (extra != null) ...[
                      const SizedBox(height: 6),
                      Text(extra!, style: AppText.cardDescription),
                    ],
                    const Spacer(),
                    if (action != null) ...[
                      const SizedBox(height: 8),
                      PrimaryButton(
                        label: action!,
                        onPressed: onAction,
                        height: 44,
                      ),
                    ],
                    if (linkAction != null)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: InkWell(
                          onTap: onLink,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, left: 8),
                            child: Text(
                              linkAction!,
                              style: AppText.meta.copyWith(
                                color: AppColors.crimson,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screens 12/13: wide image on top, title and detail below.
class TopImageCard extends StatelessWidget {
  const TopImageCard({
    super.key,
    required this.image,
    required this.title,
    required this.detail,
  });

  final String image;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return ChinguCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 353 / 108,
            child: cardImage(image, fallback: 'assets/images/thai_food.png'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitle),
                const SizedBox(height: 6),
                Text(detail, style: AppText.cardDescription),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A logo-like rounded square drawn natively (no third-party artwork bundled).
class ProviderMark extends StatelessWidget {
  const ProviderMark.calendar({super.key}) : _kind = _Mark.calendar;
  const ProviderMark.outlook({super.key}) : _kind = _Mark.outlook;
  const ProviderMark.zepto({super.key}) : _kind = _Mark.zepto;
  const ProviderMark.blinkit({super.key}) : _kind = _Mark.blinkit;
  const ProviderMark.bigbasket({super.key}) : _kind = _Mark.bigbasket;
  const ProviderMark.instamart({super.key}) : _kind = _Mark.instamart;

  final _Mark _kind;

  @override
  Widget build(BuildContext context) {
    switch (_kind) {
      case _Mark.calendar:
        return _box(
          const Color(0xFFFFFFFF),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF4285F4),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
                ),
              ),
              Container(
                width: 28,
                height: 21,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF4285F4),
                    width: 1.2,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(3),
                  ),
                ),
                child: const Text(
                  '31',
                  style: TextStyle(
                    color: Color(0xFF4285F4),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          border: true,
        );
      case _Mark.outlook:
        return _box(
          const Color(0xFFE8F1FB),
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF0F6CBD),
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Text(
              'O',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      case _Mark.zepto:
        return _box(
          const Color(0xFF5B21B6),
          const Icon(Icons.bolt_rounded, color: Color(0xFFFFD84D), size: 34),
        );
      case _Mark.blinkit:
        return _box(
          const Color(0xFFF8E45C),
          const Text(
            'blinkit',
            style: TextStyle(
              color: Color(0xFF1F7A35),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      case _Mark.bigbasket:
        return _box(
          const Color(0xFF84C225),
          const Text(
            'bb',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      case _Mark.instamart:
        return _box(
          const Color(0xFFFC8019),
          const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 26),
        );
    }
  }

  Widget _box(Color bg, Widget child, {bool border = false}) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      border: border ? Border.all(color: AppColors.border) : null,
    ),
    child: child,
  );
}

enum _Mark { calendar, outlook, zepto, blinkit, bigbasket, instamart }

/// Screen 09/11/14: provider row with mark, name, detail and a chevron.
class ProviderRow extends StatelessWidget {
  const ProviderRow({
    super.key,
    required this.mark,
    required this.title,
    required this.detail,
    this.onTap,
    this.compact = false,
  });

  final Widget mark;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ChinguCard(
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 12 : 18,
      ),
      child: Row(
        children: [
          mark,
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: AppText.cardDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.crimson,
          ),
        ],
      ),
    );
  }
}

/// A checklist row with a small crimson check (screen 10).
class CheckRow extends StatelessWidget {
  const CheckRow(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        const Icon(Icons.check_rounded, size: 16, color: AppColors.crimson),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppText.body)),
      ],
    ),
  );
}

/// A list row with a pale rose dot (screen 14).
class DotRow extends StatelessWidget {
  const DotRow(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: const BoxDecoration(
            color: AppColors.selectedFill,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppText.body)),
      ],
    ),
  );
}
