import '../models/complaint.dart';

class CategoryChartData {
  const CategoryChartData({required this.labels, required this.data});

  final List<String> labels;
  final List<int> data;

  factory CategoryChartData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CategoryChartData(labels: [], data: []);
    return CategoryChartData(
      labels: (json['labels'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      data: (json['data'] as List<dynamic>? ?? []).map(_asInt).toList(),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class DashboardStats {
  const DashboardStats({
    required this.totalComplaints,
    required this.openComplaints,
    required this.resolvedComplaints,
    required this.userCount,
    required this.categoryChart,
    required this.latestComplaints,
  });

  final int totalComplaints;
  final int openComplaints;
  final int resolvedComplaints;
  final int userCount;
  final CategoryChartData categoryChart;
  final List<Complaint> latestComplaints;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalComplaints: _asInt(json['total_complaints']),
      openComplaints: _asInt(json['open_complaints']),
      resolvedComplaints: _asInt(json['resolved_complaints']),
      userCount: _asInt(json['user_count']),
      categoryChart: CategoryChartData.fromJson(json['category_chart'] as Map<String, dynamic>?),
      latestComplaints: (json['latest_complaints'] as List<dynamic>? ?? [])
          .map((item) => Complaint.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
