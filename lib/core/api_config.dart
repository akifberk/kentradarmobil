import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

/// API taban adresi: `--dart-define=API_BASE_URL=...` veya uygulama içi ayar.
class ApiConfig {
  /// Bilgisayarınızın yerel ağ IP'si (`ipconfig` → IPv4). Değişirse burayı güncelleyin.
  static const String pcLanHost = '192.168.1.101';
  static const int apiPort = 8000;

  static String? _storedOverride;
  static bool _initialized = false;
  static bool _useEmulatorHost = false;

  static Future<void> init() async {
    if (_initialized) return;
    _useEmulatorHost = await _detectAndroidEmulator();
    _initialized = true;
  }

  static Future<bool> _detectAndroidEmulator() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return !info.isPhysicalDevice;
    } catch (_) {
      return false;
    }
  }

  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return _normalize(fromEnv);
    }
    if (_storedOverride != null && _storedOverride!.isNotEmpty) {
      return _normalize(_storedOverride!);
    }
    return _defaultForPlatform();
  }

  static String _defaultForPlatform() {
    if (kIsWeb) {
      return 'http://127.0.0.1:$apiPort/';
    }
    if (!kIsWeb && Platform.isAndroid) {
      if (_useEmulatorHost) {
        return 'http://10.0.2.2:$apiPort/';
      }
      return 'http://$pcLanHost:$apiPort/';
    }
    return 'http://127.0.0.1:$apiPort/';
  }

  static String _normalize(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return _defaultForPlatform();
    return trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  static void setStoredOverride(String? url) {
    _storedOverride = url == null || url.trim().isEmpty ? null : _normalize(url);
  }

  static bool get isPhysicalAndroid => !kIsWeb && Platform.isAndroid && !_useEmulatorHost;

  static String resolveMediaUrl(String path, String apiBase) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = apiBase.endsWith('/') ? apiBase.substring(0, apiBase.length - 1) : apiBase;
    final normalized = path.startsWith('/') ? path : '/$path';
    return '$base$normalized';
  }
}
