import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animation/chingu_animation.dart';
import '../../../core/animation/chingu_sprite.dart';
import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../store/auth_store.dart';

/// Sign in with Google. Same visual language as the chat screens.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  Future<void> _signIn(BuildContext context) async {
    final ok = await getIt<AuthStore>().signInWithGoogle();
    if (ok && context.mounted) context.go(AppRoutes.splash);
  }

  @override
  Widget build(BuildContext context) {
    final auth = getIt<AuthStore>();
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  const ChinguSprite(
                    animation: ChinguAnimation.welcomeWave,
                    size: 140,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Hey, I'm Chingu",
                    textAlign: TextAlign.center,
                    style: AppText.title.copyWith(
                      fontSize: 26,
                      height: 32 / 26,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'A friend for the little things: finding a film, planning dinner, or making room for what you enjoy.',
                    textAlign: TextAlign.center,
                    style: AppText.assistant.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 48),
                  Observer(
                    builder: (_) => _GoogleButton(
                      loading: auth.signingIn,
                      onPressed: () => _signIn(context),
                    ),
                  ),
                  Observer(
                    builder: (_) {
                      final err = auth.error;
                      if (err == null) return const SizedBox(height: 16);
                      return Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.userBubble,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(err, style: AppText.body),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'We use your Google name and email only to sign you in.\nNo calendar, email, or contacts access.',
                    textAlign: TextAlign.center,
                    style: AppText.meta.copyWith(fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.loading, required this.onPressed});

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Continue with Google',
      excludeSemantics: true,
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: const BorderSide(color: AppColors.border, width: 1.2),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: loading ? null : onPressed,
            child: Center(
              child: loading
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.crimson,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _GoogleG(),
                        const SizedBox(width: 12),
                        Text(
                          'Continue with Google',
                          style: AppText.button.copyWith(fontSize: 16),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Google's four-color "G", drawn with arcs so no image asset is needed.
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 20,
    child: CustomPaint(painter: _GPainter()),
  );
}

class _GPainter extends CustomPainter {
  const _GPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.2;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, s - stroke, s - stroke);
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const deg = 3.14159265 / 180;
    canvas.drawArc(
      rect,
      -40 * deg,
      -100 * deg,
      false,
      p(const Color(0xFFEA4335)),
    ); // red, top
    canvas.drawArc(
      rect,
      -140 * deg,
      -90 * deg,
      false,
      p(const Color(0xFFFBBC05)),
    ); // yellow, left
    canvas.drawArc(
      rect,
      130 * deg,
      -100 * deg,
      false,
      p(const Color(0xFF34A853)),
    ); // green, bottom
    canvas.drawArc(
      rect,
      30 * deg,
      -30 * deg,
      false,
      p(const Color(0xFF4285F4)),
    ); // blue, right
    final bar = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(s * 0.5, s * 0.5 - stroke / 2, s * 0.5, stroke),
      bar,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
