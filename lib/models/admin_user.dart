class AdminUser {
  const AdminUser({
    required this.id,
    required this.username,
    required this.email,
    required this.isStaff,
    required this.role,
    required this.phone,
    required this.isActive,
    required this.dateJoined,
  });

  final int id;
  final String username;
  final String email;
  final bool isStaff;
  final String role;
  final String phone;
  final bool isActive;
  final String dateJoined;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: _asInt(json['id']),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isStaff: _asBool(json['is_staff']),
      role: json['role']?.toString() ?? 'standard',
      phone: json['phone']?.toString() ?? '',
      isActive: json.containsKey('is_active') ? _asBool(json['is_active']) : true,
      dateJoined: json['date_joined']?.toString() ?? '',
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _asBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value?.toString().toLowerCase();
    return text == 'true' || text == '1' || text == 'yes';
  }
}
