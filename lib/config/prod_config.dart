import 'environment.dart';

class ProdConfig extends AppConfig {
  // TODO: switch to the production gateway once Chingu is deployed there.
  @override
  String get baseUrl => 'https://dev-api.novacommunicate.com/api';

  @override
  bool get showPrototypeTour => false;

  @override
  String get name => 'prod';
}
