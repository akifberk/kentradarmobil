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
    final rawStaff = json['is_staff'];
    final isStaff = rawStaff is bool ? rawStaff : rawStaff == 1 || rawStaff == '1';
    final rawActive = json['is_active'];
    final isActive = rawActive is bool ? rawActive : rawActive != false;

    return AdminUser(
      id: json['id'] as int,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isStaff: isStaff,
      role: json['role']?.toString() ?? 'standard',
      phone: json['phone']?.toString() ?? '',
      isActive: isActive,
      dateJoined: json['date_joined']?.toString() ?? '',
    );
  }
}
