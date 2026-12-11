import 'bootstrap.dart';
import 'config/environment.dart';

/// Default entry point. Uses the staging (dev) API until production exists.
Future<void> main() => bootstrap(EnvironmentType.dev);
