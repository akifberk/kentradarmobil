class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.email,
    required this.isStaff,
    required this.role,
  });

  final int id;
  final String username;
  final String email;
  final bool isStaff;
  final String role;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;

    final rawStaff = json['is_staff'];
    final isStaff = rawStaff is bool
        ? rawStaff
        : rawStaff == 1 || rawStaff == '1' || rawStaff == true;

    return AppUser(
      id: id,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isStaff: isStaff,
      role: json['role']?.toString() ?? 'standard',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'is_staff': isStaff,
        'role': role,
      };
}
