import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'chingu_animation.dart';

/// Plays a Chingu sprite-sheet animation inside a fixed square frame, so
/// changing poses never move the layout. Honors the OS reduced-motion setting
/// by showing a static pose. Calls [onComplete] when a one-shot finishes.
class ChinguSprite extends StatefulWidget {
  const ChinguSprite({
    super.key,
    required this.animation,
    this.size = 72,
    this.onComplete,
  });

  final ChinguAnimation animation;
  final double size;
  final VoidCallback? onComplete;

  @override
  State<ChinguSprite> createState() => _ChinguSpriteState();
}

class _ChinguSpriteState extends State<ChinguSprite>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  ui.Image? _sheet;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  int _frame = 0;
  bool _completed = false;
  bool _reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _resolve();
  }

  @override
  void didUpdateWidget(ChinguSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _ticker.stop();
      _completed = false;
      _frame = 0;
      _resolve();
    }
  }

  void _resolve() {
    final stream = AssetImage(
      widget.animation.asset,
    ).resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key && _sheet != null) {
      _start();
      return;
    }
    if (_listener != null) _stream?.removeListener(_listener!);
    _listener = ImageStreamListener((info, _) {
      if (!mounted) return;
      setState(() => _sheet = info.image);
      _start();
    });
    _stream = stream..addListener(_listener!);
  }

  void _start() {
    if (_reducedMotion) {
      _ticker.stop();
      setState(() => _frame = widget.animation.restingFrame);
      if (!widget.animation.loop && !_completed) {
        _completed = true;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => widget.onComplete?.call(),
        );
      }
      return;
    }
    if (!_ticker.isActive) _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final anim = widget.animation;
    final ms = elapsed.inMilliseconds;
    final frame = anim.frameAt(ms);
    if (frame != _frame) setState(() => _frame = frame);
    if (!anim.loop && ms >= anim.totalMs && !_completed) {
      _completed = true;
      _ticker.stop();
      widget.onComplete?.call();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.animation.semantics,
      child: SizedBox.square(
        dimension: widget.size,
        child: _sheet == null
            ? null
            : CustomPaint(
                painter: _SheetPainter(
                  _sheet!,
                  _frame,
                  widget.animation.frameCount,
                ),
              ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.sheet, this.frame, this.frameCount);

  final ui.Image sheet;
  final int frame;
  final int frameCount;

  @override
  void paint(Canvas canvas, Size size) {
    final fw = sheet.width / frameCount;
    final fh = sheet.height.toDouble();
    final src = Rect.fromLTWH(fw * frame, 0, fw, fh);
    // Fit the frame inside the box, preserving aspect ratio.
    final scale = (size.width / fw) < (size.height / fh)
        ? size.width / fw
        : size.height / fh;
    final w = fw * scale, h = fh * scale;
    final dst = Rect.fromLTWH(
      (size.width - w) / 2,
      (size.height - h) / 2,
      w,
      h,
    );
    canvas.drawImageRect(
      sheet,
      src,
      dst,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.frame != frame || old.sheet != sheet;
}

/// Decode every sheet up front so the first frame never flashes empty.
Future<void> precacheChinguSheets(BuildContext context) async {
  for (final a in ChinguAnimation.values) {
    await precacheImage(AssetImage(a.asset), context);
  }
}
