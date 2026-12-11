import 'environment.dart';

class DevConfig extends AppConfig {
  // Merai's staging gateway. Only /api/chingu/* is routed to Chingu.
  @override
  String get baseUrl => 'https://dev-api.novacommunicate.com/api';

  @override
  String get name => 'dev';
}
