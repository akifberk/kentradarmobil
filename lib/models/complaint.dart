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
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'other',
      categoryLabel: json['category_label'] as String? ?? 'Diğer',
      status: json['status'] as String? ?? 'open',
      statusLabel: json['status_label'] as String? ?? 'Açık',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      createdAt: json['created_at'] as String? ?? '',
      photoUrl: json['photo_url'] as String? ?? '',
    );
  }

  String resolvedPhotoUrl(String apiBase) => ApiConfig.resolveMediaUrl(photoUrl, apiBase);
}
