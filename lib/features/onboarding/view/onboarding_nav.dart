import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/di.dart';
import '../../../core/routes/app_routes.dart';
import '../../auth/store/auth_store.dart';
import '../../chat/store/chat_store.dart';
import '../store/onboarding_store.dart';

/// Leaves onboarding for the chat, optionally sending [message] first.
Future<void> finishOnboarding(BuildContext context, {String? message}) async {
  final user = getIt<AuthStore>().user;
  if (user != null) await getIt<OnboardingStore>().markOnboarded(user.id);
  getIt<AuthStore>().lastSignInWasNew = false;
  if (message != null) getIt<ChatStore>().queue(message);
  if (context.mounted) context.go(AppRoutes.chat);
}
