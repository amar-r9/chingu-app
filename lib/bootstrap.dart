import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'config/environment.dart';
import 'core/di/di.dart';
import 'core/network/api_client.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'features/auth/store/auth_store.dart';

Future<void> bootstrap(EnvironmentType environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
  );

  Environment.setEnvironment(environment: environment);
  await initDI();
  await getIt<AuthStore>().restoreSession();

  ApiClient.onSessionExpired = () async {
    await getIt<AuthStore>().clearLocalSession();
    appRouter.go(AppRoutes.signIn);
  };

  runApp(const ChinguApp());
}
