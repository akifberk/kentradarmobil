import 'package:flutter_test/flutter_test.dart';

import 'package:kentradar/controllers/app_controller.dart';
import 'package:kentradar/main.dart';
import 'package:kentradar/services/api_service.dart';
import 'package:kentradar/services/location_service.dart';
import 'package:kentradar/services/notification_service.dart';
import 'package:kentradar/services/permission_service.dart';
import 'package:kentradar/services/storage_service.dart';

void main() {
  testWidgets('KentRadar login screen renders', (WidgetTester tester) async {
    final controller = AppController(
      api: ApiService(),
      storage: StorageService(),
      location: LocationService(),
      notifications: NotificationService(),
      permissions: PermissionService(),
    );

    await tester.pumpWidget(MyApp(controller: controller));

    expect(find.text('KentRadar'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsOneWidget);
  });
}
