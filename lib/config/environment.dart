import 'dev_config.dart';
import 'local_config.dart';
import 'prod_config.dart';

/// Everything that changes between environments lives here, never in code.
abstract class AppConfig {
  /// Gateway base URL. Chingu paths are appended, e.g. `$baseUrl/chingu/health`.
  String get baseUrl;

  /// OAuth "Web application" client ID from Google Cloud. Google puts it in the
  /// ID token's audience, and the backend checks it. Required on Android.
  String get googleServerClientId => const String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: GoogleClientIds.server,
  );

  /// OAuth "iOS" client ID. Required on iOS (also set the reversed form in
  /// ios/Flutter/GoogleSignIn.xcconfig).
  String get googleIosClientId => const String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue: GoogleClientIds.ios,
  );

  /// Microsoft Entra (Azure) app registration for Outlook calendar. Empty
  /// until it exists: the Outlook row then says it isn't set up yet.
  String get microsoftClientId => const String.fromEnvironment(
    'MICROSOFT_CLIENT_ID',
    defaultValue: MicrosoftClientIds.app,
  );

  /// Shows the "Preview upcoming screens" entry in settings (screens 06-15).
  bool get showPrototypeTour => true;

  String get name;
}

/// Paste the Google OAuth client IDs here once they exist (or pass them with
/// --dart-define). Leave empty to show a friendly "not set up yet" message.
class GoogleClientIds {
  static const server =
      '77039679890-g3cemedmlnsgm2f1j88h9c9bdr0qq0c9.apps.googleusercontent.com';
  static const ios =
      '77039679890-9kmivpq547vh4p9fe2iklfq41k8bum2j.apps.googleusercontent.com';
}

/// Paste the Microsoft app (client) ID here once the Entra app registration
/// exists (README: Outlook calendar setup), or pass --dart-define.
class MicrosoftClientIds {
  static const app = '';
}

class Environment {
  static late EnvironmentType env;
  static late AppConfig config;

  static void setEnvironment({required EnvironmentType environment}) {
    env = environment;
    switch (env) {
      case EnvironmentType.local:
        config = LocalConfig();
      case EnvironmentType.dev:
        config = DevConfig();
      case EnvironmentType.prod:
        config = ProdConfig();
    }
  }
}

enum EnvironmentType { local, dev, prod }
