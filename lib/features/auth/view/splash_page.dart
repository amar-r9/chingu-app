import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/animation/chingu_animation.dart';
import '../../../core/animation/chingu_sprite.dart';
import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../onboarding/store/onboarding_store.dart';
import '../store/auth_store.dart';

/// Decides where to go: sign-in, first-time onboarding, or the chat.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route();
  }

  bool _started = false;

  Future<void> _route() async {
    if (_started) return;
    _started = true;
    await precacheChinguSheets(context);
    final auth = getIt<AuthStore>();
    if (!mounted) return;
    if (!auth.isSignedIn) {
      context.go(AppRoutes.signIn);
      return;
    }
    auth.refreshProfile();
    final onboarded = await getIt<OnboardingStore>().isOnboarded(auth.user!.id);
    if (!mounted) return;
    final firstTime = auth.lastSignInWasNew || !onboarded;
    context.go(firstTime ? AppRoutes.welcome : AppRoutes.chat);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: ChinguSprite(animation: ChinguAnimation.idleBlink, size: 96),
      ),
    );
  }
}
