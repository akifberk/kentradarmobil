import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/admin_user.dart';
import '../models/app_user.dart';
import '../models/complaint.dart';
import '../models/dashboard_stats.dart';
import '../models/picked_image.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  static String get baseUrl => ApiConfig.baseUrl;

  final http.Client _client;
  String? token;

  Map<String, String> get _jsonHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Token $token',
  };

  Map<String, String> get _authHeaders => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Token $token',
  };

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final response = await _post('${baseUrl}api/mobile/register/', {
      'username': username,
      'email': email,
      'password': password,
      'phone': phone,
    });
    return _decodeAuth(response);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _post('${baseUrl}api/mobile/login/', {
      'username': username,
      'password': password,
    });
    return _decodeAuth(response);
  }

  Future<void> logout() async {
    if (token != null) {
      await _post('${baseUrl}api/mobile/logout/', {});
    }
    token = null;
  }

  Future<void> passwordReset(String email) async {
    final response = await _post('${baseUrl}api/mobile/password-reset/', {
      'email': email,
    });
    _ensureSuccess(response);
  }

  Future<List<Complaint>> fetchComplaints() async {
    final response = await _get('${baseUrl}api/mobile/complaints/');
    final data = _decode(response);
    return _parseComplaintList(data);
  }

  Future<Complaint> createComplaint({
    required String title,
    required String description,
    required String category,
    required double latitude,
    required double longitude,
    PickedImage? photo,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${baseUrl}api/mobile/complaints/'),
    );
    request.headers.addAll(_authHeaders);
    request.fields.addAll({
      'title': title,
      'description': description,
      'category': category,
      'latitude': _coordinateField(latitude),
      'longitude': _coordinateField(longitude),
    });
    if (photo != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'photo',
          photo.bytes,
          filename: photo.filename,
        ),
      );
    }

    final streamed = await _sendMultipart(request);
    final response = await http.Response.fromStream(streamed);
    final data = _decode(response);
    return Complaint.fromJson(_extractObject(data, 'complaint'));
  }

  Future<Complaint> updateComplaint(Complaint complaint, String status) async {
    final response =
        await _patch('${baseUrl}api/mobile/complaints/${complaint.id}/', {
          'title': complaint.title,
          'description': complaint.description,
          'category': complaint.category,
          'latitude': _coordinateValue(complaint.latitude),
          'longitude': _coordinateValue(complaint.longitude),
          'status': status,
        });
    final data = _decode(response);
    return Complaint.fromJson(_extractObject(data, 'complaint'));
  }

  Future<void> deleteComplaint(int id) async {
    final response = await _delete('${baseUrl}api/mobile/complaints/$id/');
    _ensureSuccess(response);
  }

  Future<DashboardStats> fetchPanel() async {
    final response = await _get('${baseUrl}api/mobile/panel/');
    return DashboardStats.fromJson(_decode(response));
  }

  Future<({List<Complaint> complaints, int total})> fetchReportWithTotal({
    String? category,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    final query = <String, String>{
      if (category != null && category.isNotEmpty) 'category': category,
      if (status != null && status.isNotEmpty) 'status': status,
      if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
      if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
    };
    final uri = Uri.parse(
      '${baseUrl}api/mobile/report/',
    ).replace(queryParameters: query);
    final response = await _get(uri.toString());
    final data = _decode(response);
    return (
      complaints: _parseComplaintList(data),
      total: _asInt(data['total']),
    );
  }

  Future<List<AdminUser>> fetchUsers() async {
    final response = await _get('${baseUrl}api/mobile/users/');
    final data = _decode(response);
    final raw = data['users'];
    if (raw is! List<dynamic>) {
      throw const ApiException('Kullanıcı listesi okunamadı.');
    }
    return raw
        .map((item) => AdminUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<AdminUser> updateUser(
    int id, {
    bool? isStaff,
    String? role,
    bool? isActive,
  }) async {
    final body = <String, dynamic>{};
    if (isStaff != null) body['is_staff'] = isStaff;
    if (role != null) body['role'] = role;
    if (isActive != null) body['is_active'] = isActive;
    final response = await _patch('${baseUrl}api/mobile/users/$id/', body);
    final data = _decode(response);
    return AdminUser.fromJson(_extractObject(data, 'user'));
  }

  Future<void> deleteUser(int id) async {
    final response = await _delete('${baseUrl}api/mobile/users/$id/');
    _ensureSuccess(response);
  }

  void dispose() => _client.close();

  Future<http.Response> _post(String url, Map<String, dynamic> body) {
    return _run(
      () => _client.post(
        Uri.parse(url),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      ),
    );
  }

  Future<http.Response> _patch(String url, Map<String, dynamic> body) {
    return _run(
      () => _client.patch(
        Uri.parse(url),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      ),
    );
  }

  Future<http.Response> _get(String url) {
    return _run(() => _client.get(Uri.parse(url), headers: _authHeaders));
  }

  Future<http.Response> _delete(String url) {
    return _run(() => _client.delete(Uri.parse(url), headers: _jsonHeaders));
  }

  Future<http.StreamedResponse> _sendMultipart(http.MultipartRequest request) {
    return _run(() => _client.send(request));
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on http.ClientException catch (e) {
      throw ApiException(
        'Sunucuya bağlanılamadı.\n'
        '${e.message}\n'
        'Canlı API adresi: $baseUrl',
      );
    }
  }

  List<Complaint> _parseComplaintList(Map<String, dynamic> data) {
    final raw = data['complaints'] ?? data['results'];
    if (raw is! List<dynamic>) {
      throw const ApiException('Şikayet listesi okunamadı.');
    }
    return raw
        .map((item) => Complaint.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> _decodeAuth(http.Response response) {
    final data = _decode(response);
    final tokenValue = data['token'] ?? data['key'] ?? data['auth_token'];
    if (tokenValue == null || tokenValue.toString().isEmpty) {
      throw const ApiException('Sunucu oturum anahtarı döndürmedi.');
    }
    token = tokenValue.toString();

    final userJson = data['user'];
    if (userJson is! Map<String, dynamic>) {
      throw const ApiException('Sunucu kullanıcı bilgisi döndürmedi.');
    }
    data['user'] = AppUser.fromJson(userJson);
    return data;
  }

  Map<String, dynamic> _decode(http.Response response) {
    final body = _parseBody(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(_errorMessage(body, response.statusCode));
    }
    return body;
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(_parseBody(response), response.statusCode),
      );
    }
  }

  Map<String, dynamic> _parseBody(http.Response response) {
    if (response.body.isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw ApiException(
        'Sunucudan beklenmeyen yanıt (${response.statusCode}).',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      final body = response.body;
      final preview = body.length > 120 ? '${body.substring(0, 120)}...' : body;
      throw ApiException(
        'Sunucu JSON döndürmedi (${response.statusCode}).\n'
        'API adresi doğru mu?\n$preview',
      );
    }
  }

  Map<String, dynamic> _extractObject(Map<String, dynamic> data, String key) {
    final value = data[key] ?? data;
    if (value is Map<String, dynamic>) return value;
    throw ApiException('$key verisi okunamadı.');
  }

  int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _coordinateField(double value) =>
      _coordinateValue(value).toStringAsFixed(6);

  double _coordinateValue(double value) =>
      double.parse(value.toStringAsFixed(6));

  String _errorMessage(Map<String, dynamic> body, int statusCode) {
    for (final key in ['error', 'detail', 'message']) {
      final value = body[key];
      if (value != null && value.toString().isNotEmpty) return value.toString();
    }

    final errors = body['errors'] ?? body['non_field_errors'];
    if (errors is Map) {
      final parts = <String>[];
      errors.forEach((key, value) {
        if (value is List) {
          parts.add('$key: ${value.join(', ')}');
        } else {
          parts.add('$key: $value');
        }
      });
      if (parts.isNotEmpty) return parts.join('\n');
    }
    if (errors is List) return errors.join('\n');

    if (statusCode == 400) return 'İstek geçersiz (400).';
    if (statusCode == 401 || statusCode == 403) {
      return 'Yetkisiz erişim ($statusCode).';
    }
    if (statusCode == 404) {
      return 'API bulunamadı ($statusCode). Adres: $baseUrl';
    }
    return 'İşlem başarısız ($statusCode).';
  }
}
