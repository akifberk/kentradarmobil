import 'package:flutter/foundation.dart';

import '../core/api_config.dart';
import '../models/admin_user.dart';
import '../models/app_user.dart';
import '../models/complaint.dart';
import '../models/picked_image.dart';
import '../models/dashboard_stats.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/permission_service.dart';
import '../services/storage_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.api,
    required this.storage,
    required this.location,
    required this.notifications,
    required this.permissions,
  });

  final ApiService api;
  final StorageService storage;
  final LocationService location;
  final NotificationService notifications;
  final PermissionService permissions;

  AppUser? user;
  List<Complaint> complaints = [];
  List<Complaint> reportComplaints = [];
  List<AdminUser> adminUsers = [];
  DashboardStats? stats;
  int reportTotal = 0;
  bool loading = false;
  bool bootstrapping = false;
  String? error;

  bool get isLoggedIn => api.token != null && user != null;
  bool get isStaff => user?.isStaff ?? false;

  Future<void> bootstrap() async {
    bootstrapping = true;
    notifyListeners();
    try {
      await ApiConfig.init();
      final savedUrl = await storage.readApiBaseUrl();
      if (savedUrl != null && _isLocalDevUrl(savedUrl)) {
        await storage.clearApiBaseUrl();
        ApiConfig.setStoredOverride(null);
      } else {
        ApiConfig.setStoredOverride(savedUrl);
      }
      await notifications.init();
      api.token = await storage.readToken();
      user = await storage.readUser();
      if (api.token != null && user == null) {
        await storage.clearSession();
        api.token = null;
      }
      if (isLoggedIn) {
        await loadComplaints(silent: true);
      }
    } finally {
      bootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> login(String username, String password) async {
    await _guard(() async {
      final data = await api.login(username, password);
      user = data['user'] as AppUser;
      await storage.saveToken(api.token!);
      await storage.saveUser(user!);
    });
    if (isLoggedIn) {
      await _loadComplaintsAfterAuth();
    }
  }

  Future<void> register(String username, String email, String password, String phone) async {
    await _guard(() async {
      final data = await api.register(username: username, email: email, password: password, phone: phone);
      user = data['user'] as AppUser;
      await storage.saveToken(api.token!);
      await storage.saveUser(user!);
    });
    if (isLoggedIn) {
      await _loadComplaintsAfterAuth();
    }
  }

  Future<void> setApiBaseUrl(String? url) async {
    if (url == null || url.trim().isEmpty) {
      await storage.clearApiBaseUrl();
      ApiConfig.setStoredOverride(null);
    } else {
      final normalized = url.trim();
      await storage.saveApiBaseUrl(normalized);
      ApiConfig.setStoredOverride(normalized);
    }
    notifyListeners();
  }

  String get apiBaseUrl => ApiConfig.baseUrl;

  Future<void> _loadComplaintsAfterAuth() async {
    try {
      await loadComplaints(silent: true);
    } catch (_) {
      // Giriş başarılı; liste ana ekranda yenilenebilir.
    }
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      api.token = null;
    }
    await storage.clearSession();
    user = null;
    complaints = [];
    reportComplaints = [];
    adminUsers = [];
    stats = null;
    reportTotal = 0;
    error = null;
    notifyListeners();
  }

  Future<void> resetPassword(String email) async {
    await _guard(() => api.passwordReset(email));
  }

  Future<void> loadComplaints({bool silent = false}) async {
    await _guard(() async {
      complaints = await api.fetchComplaints();
    }, silent: silent);
  }

  Future<void> createComplaint({
    required String title,
    required String description,
    required String category,
    PickedImage? photo,
  }) async {
    await _guard(() async {
      if (!await permissions.ensureLocation()) {
        throw ApiException('Konum izni verilmedi. Ayarlardan konum iznini açın.');
      }
      final position = await location.currentPosition();
      await api.createComplaint(
        title: title,
        description: description,
        category: category,
        latitude: position.latitude,
        longitude: position.longitude,
        photo: photo,
      );
      await loadComplaints(silent: true);
    });
  }

  Future<void> updateStatus(Complaint complaint, String status) async {
    await _guard(() async {
      await api.updateComplaint(complaint, status);
      await loadComplaints(silent: true);
    });
  }

  Future<void> deleteComplaint(int id) async {
    await _guard(() async {
      await api.deleteComplaint(id);
      await loadComplaints(silent: true);
    });
  }

  Future<void> loadPanel() async {
    await _guard(() async {
      stats = await api.fetchPanel();
      await notifications.showCriticalOpenCount(stats!.openComplaints);
    });
  }

  Future<void> loadReport({
    String? category,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    await _guard(() async {
      final result = await api.fetchReportWithTotal(
        category: category,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );
      reportComplaints = result.complaints;
      reportTotal = result.total;
    });
  }

  Future<void> loadUsers() async {
    if (!isStaff) return;
    await _guard(() async {
      adminUsers = await api.fetchUsers();
    });
  }

  Future<void> toggleUserStaff(AdminUser adminUser) async {
    await _guard(() async {
      await api.updateUser(adminUser.id, isStaff: !adminUser.isStaff);
      await loadUsers();
    });
  }

  Future<void> deleteUser(int id) async {
    await _guard(() async {
      await api.deleteUser(id);
      await loadUsers();
    });
  }

  Future<void> _guard(Future<void> Function() action, {bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      notifyListeners();
    }
    try {
      await action();
      if (!silent) {
        error = null;
      }
    } catch (exception) {
      if (!silent) {
        error = _messageFrom(exception);
      }
    } finally {
      if (!silent) {
        loading = false;
      }
      notifyListeners();
    }
  }

  bool _isLocalDevUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('127.0.0.1') ||
        lower.contains('localhost') ||
        lower.contains('10.0.2.2') ||
        lower.contains('192.168.') ||
        lower.startsWith('http://');
  }

  String _messageFrom(Object exception) {
    if (exception is ApiException) {
      return exception.message;
    }
    final text = exception.toString();
    const prefix = 'Exception: ';
    if (text.startsWith(prefix)) {
      return text.substring(prefix.length);
    }
    return text;
  }

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
