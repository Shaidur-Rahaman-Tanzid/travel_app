/// Review model for storing user reviews of destinations
class ReviewModel {
  final String id; // Unique review ID
  final String userId; // User ID who wrote the review
  final String userName; // Username of reviewer
  final String userEmail; // Email of reviewer
  final double rating; // Rating 1-5 stars
  final String comment; // Review text
  final DateTime timestamp; // When review was posted
  final DateTime? updatedAt; // When review was last updated

  ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.rating,
    required this.comment,
    required this.timestamp,
    this.updatedAt,
  });

  /// Factory constructor to create ReviewModel from JSON (Firebase)
  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Anonymous',
      userEmail: json['userEmail'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  /// Convert ReviewModel to JSON for Firebase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'rating': rating,
      'comment': comment,
      'timestamp': timestamp.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Create a copy of ReviewModel with updated fields
  ReviewModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    double? rating,
    String? comment,
    DateTime? timestamp,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      timestamp: timestamp ?? this.timestamp,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
