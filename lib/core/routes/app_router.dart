import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/store/auth_store.dart';
import '../../features/auth/view/sign_in_page.dart';
import '../../features/auth/view/splash_page.dart';
import '../../features/chat/view/chat_page.dart';
import '../../features/memories/view/memories_page.dart';
import '../../features/onboarding/view/first_chat_page.dart';
import '../../features/onboarding/view/interests_page.dart';
import '../../features/onboarding/view/memory_choice_page.dart';
import '../../features/onboarding/view/welcome_page.dart';
import '../../features/preview/view/preview_list_page.dart';
import '../../features/preview/view/preview_screen_page.dart';
import '../../features/settings/view/settings_page.dart';
import '../di/di.dart';
import 'app_routes.dart';

final appRouter = createRouter();

GoRouter createRouter({String initialLocation = AppRoutes.splash}) => GoRouter(
  initialLocation: initialLocation,
  redirect: (context, state) {
    final signedIn = getIt<AuthStore>().isSignedIn;
    final loc = state.matchedLocation;
    if (!signedIn && !AppRoutes.public.contains(loc)) return AppRoutes.signIn;
    if (signedIn && loc == AppRoutes.signIn) return AppRoutes.splash;
    return null;
  },
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
    GoRoute(path: AppRoutes.signIn, builder: (_, _) => const SignInPage()),
    GoRoute(
      path: AppRoutes.welcome,
      pageBuilder: (_, s) => _fade(s, const WelcomePage()),
    ),
    GoRoute(
      path: AppRoutes.interests,
      builder: (_, s) =>
          InterestsPage(initialTopic: s.uri.queryParameters['topic']),
    ),
    GoRoute(
      path: AppRoutes.memoryChoice,
      builder: (_, _) => const MemoryChoicePage(),
    ),
    GoRoute(
      path: AppRoutes.firstChat,
      builder: (_, _) => const FirstChatPage(),
    ),
    GoRoute(
      path: AppRoutes.chat,
      pageBuilder: (_, s) => _fade(s, const ChatPage()),
    ),
    GoRoute(path: AppRoutes.memories, builder: (_, _) => const MemoriesPage()),
    GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsPage()),
    GoRoute(
      path: AppRoutes.preview,
      builder: (_, _) => const PreviewListPage(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (_, s) => PreviewScreenPage(id: s.pathParameters['id']!),
        ),
      ],
    ),
  ],
);

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
    );
