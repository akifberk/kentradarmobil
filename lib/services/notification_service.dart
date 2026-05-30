import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    if (kIsWeb) {
      return;
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);

    if (defaultTargetPlatform == TargetPlatform.android) {
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  Future<void> showCriticalOpenCount(int count) async {
    if (kIsWeb || count < 5) {
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'kentradar_alerts',
        'KentRadar Uyarıları',
        channelDescription: 'Kritik şikayet eşiği bildirimleri',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      1,
      'Kritik şikayet eşiği',
      'Açık şikayet sayısı $count oldu.',
      details,
    );
  }
}
