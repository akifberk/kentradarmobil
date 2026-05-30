import 'package:flutter/material.dart';

import 'controllers/app_controller.dart';
import 'core/app_theme.dart';
import 'services/api_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/permission_service.dart';
import 'services/storage_service.dart';
import 'views/auth/login_view.dart';
import 'views/home_view.dart';
import 'widgets/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(
    api: ApiService(),
    storage: StorageService(),
    location: LocationService(),
    notifications: NotificationService(),
    permissions: PermissionService(),
  );
  await controller.bootstrap();
  runApp(MyApp(controller: controller));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'KentRadar',
        theme: AppTheme.light(),
        home: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            if (controller.bootstrapping) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            return controller.isLoggedIn ? const HomeView() : const LoginView();
          },
        ),
      ),
    );
  }
}
