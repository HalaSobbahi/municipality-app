
class ReportModel {
  final int? id;
  final String userId;
  final String category;
  final String description;
  final List<String> photoUrls;
  final double? latitude;
  final double? longitude;
  final String status;
  final DateTime? createdAt;

  const ReportModel({
    this.id,
    required this.userId,
    required this.category,
    required this.description,
    this.photoUrls = const [],
    this.latitude,
    this.longitude,
    this.status = 'pending',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'category': category,
      'description': description,
      'photo_urls': photoUrls,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'] as int?,
      userId: map['user_id'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      photoUrls: List<String>.from(map['photo_urls'] ?? []),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      status: map['status'] as String? ?? 'pending',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }
}
