class SubmissionModel {
  final String id;
  final String userId;
  final Map<String, dynamic> answers;
  final double? latitude;
  final double? longitude;
  final DateTime timestamp;
  final bool isSynced;

  SubmissionModel({
    required this.id,
    required this.userId,
    required this.answers,
    this.latitude,
    this.longitude,
    required this.timestamp,
    this.isSynced = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'answers': answers,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': timestamp.toIso8601String(),
        'isSynced': isSynced,
      };

  factory SubmissionModel.fromJson(Map<String, dynamic> json) => SubmissionModel(
        id: json['id'] ?? '',
        userId: json['userId'] ?? '',
        answers: Map<String, dynamic>.from(json['answers'] ?? {}),
        latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
        longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'])
            : DateTime.now(),
        isSynced: json['isSynced'] ?? false,
      );

  SubmissionModel copyWith({
    String? id,
    String? userId,
    Map<String, dynamic>? answers,
    double? latitude,
    double? longitude,
    DateTime? timestamp,
    bool? isSynced,
  }) {
    return SubmissionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      answers: answers ?? this.answers,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
