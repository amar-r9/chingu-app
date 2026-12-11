import 'environment.dart';

class LocalConfig extends AppConfig {
  // The copy running on Amar's PC, published with Tailscale Funnel
  // (`tailscale funnel --bg --set-path /api/chingu http://127.0.0.1:8087/chingu`).
  @override
  String get baseUrl => 'https://amar.tailab236e.ts.net/api';

  @override
  String get name => 'local';
}
