class AppRoutes {
  static const splash = '/';
  static const signIn = '/sign-in';

  // Onboarding, screens 01-04
  static const welcome = '/welcome';
  static const interests = '/interests';
  static const memoryChoice = '/memory-choice';
  static const firstChat = '/first-chat';

  // Screen 05 (and the live chat)
  static const chat = '/chat';

  // Screen 16 and settings
  static const memories = '/memories';
  static const settings = '/settings';

  // Screens 06-15 as a guided preview (features not in phase 0)
  static const preview = '/preview';
  static String previewScreen(String id) => '/preview/$id';

  static const public = {splash, signIn};
}
