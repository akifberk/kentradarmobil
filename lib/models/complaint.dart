import '../core/api_config.dart';

class Complaint {
  const Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.categoryLabel,
    required this.status,
    required this.statusLabel,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.photoUrl = '',
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final String categoryLabel;
  final String status;
  final String statusLabel;
  final double latitude;
  final double longitude;
  final String createdAt;
  final String photoUrl;

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: _asInt(json['id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'other',
      categoryLabel: json['category_label']?.toString() ?? json['category']?.toString() ?? 'Diğer',
      status: json['status']?.toString() ?? 'open',
      statusLabel: json['status_label']?.toString() ?? _statusLabel(json['status']?.toString()),
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      createdAt: json['created_at']?.toString() ?? '',
      photoUrl: (json['photo_url'] ?? json['photo'] ?? '').toString(),
    );
  }

  String resolvedPhotoUrl(String apiBase) => ApiConfig.resolveMediaUrl(photoUrl, apiBase);

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _statusLabel(String? status) {
    return switch (status) {
      'in_progress' => 'İşlemde',
      'resolved' => 'Çözüldü',
      _ => 'Açık',
    };
  }
}
