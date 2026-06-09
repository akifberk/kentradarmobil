/// API taban adresi: `--dart-define=API_BASE_URL=...` veya uygulama içi ayar.
class ApiConfig {
  /// Canlı Django projesinin adresi. APK fiziksel telefonda doğrudan buraya bağlanır.
  static const String productionBaseUrl = 'https://mehmetakifberk.com.tr/';

  static String? _storedOverride;
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
  }

  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return _normalize(fromEnv);
    }
    if (_storedOverride != null && _storedOverride!.isNotEmpty) {
      return _normalize(_storedOverride!);
    }
    return productionBaseUrl;
  }

  static String _normalize(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return productionBaseUrl;
    return trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  static void setStoredOverride(String? url) {
    _storedOverride = url == null || url.trim().isEmpty ? null : _normalize(url);
  }

  static bool get isProductionApi => baseUrl == productionBaseUrl;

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
