class Review {
  final String id;
  final String reviewerId;
  final String revieweeId;
  final String reviewerName;
  final String reviewerImageUrl;
  final double rating;
  final String comment;
  final List<String> tags;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isVerified;
  final String userType; // broker, driver, transporter, fleet_owner

  Review({
    required this.id,
    required this.reviewerId,
    required this.revieweeId,
    required this.reviewerName,
    this.reviewerImageUrl = '',
    required this.rating,
    required this.comment,
    this.tags = const [],
    this.imageUrl,
    required this.createdAt,
    this.updatedAt,
    this.isVerified = false,
    required this.userType,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      reviewerId: json['reviewerId'] as String,
      revieweeId: json['revieweeId'] as String,
      reviewerName: json['reviewerName'] as String,
      reviewerImageUrl: json['reviewerImageUrl'] as String? ?? '',
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      tags: List<String>.from(json['tags'] ?? []),
      imageUrl: json['imageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      isVerified: json['isVerified'] as bool? ?? false,
      userType: json['userType'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reviewerId': reviewerId,
      'revieweeId': revieweeId,
      'reviewerName': reviewerName,
      'reviewerImageUrl': reviewerImageUrl,
      'rating': rating,
      'comment': comment,
      'tags': tags,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isVerified': isVerified,
      'userType': userType,
    };
  }

  Review copyWith({
    String? id,
    String? reviewerId,
    String? revieweeId,
    String? reviewerName,
    String? reviewerImageUrl,
    double? rating,
    String? comment,
    List<String>? tags,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isVerified,
    String? userType,
  }) {
    return Review(
      id: id ?? this.id,
      reviewerId: reviewerId ?? this.reviewerId,
      revieweeId: revieweeId ?? this.revieweeId,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewerImageUrl: reviewerImageUrl ?? this.reviewerImageUrl,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      tags: tags ?? this.tags,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isVerified: isVerified ?? this.isVerified,
      userType: userType ?? this.userType,
    );
  }
}

class ReviewStats {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution; // star -> count
  final List<String> topTags;

  ReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
    required this.topTags,
  });

  factory ReviewStats.fromReviews(List<Review> reviews) {
    if (reviews.isEmpty) {
      return ReviewStats(
        averageRating: 0.0,
        totalReviews: 0,
        ratingDistribution: {},
        topTags: [],
      );
    }

    final totalRating = reviews.fold(0.0, (sum, review) => sum + review.rating);
    final averageRating = totalRating / reviews.length;

    final ratingDistribution = <int, int>{};
    for (var review in reviews) {
      final starRating = review.rating.round();
      ratingDistribution[starRating] =
          (ratingDistribution[starRating] ?? 0) + 1;
    }

    final tagCounts = <String, int>{};
    for (var review in reviews) {
      for (var tag in review.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    final sortedEntries = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topTags = sortedEntries.take(5).map((e) => e.key).toList();

    return ReviewStats(
      averageRating: averageRating,
      totalReviews: reviews.length,
      ratingDistribution: ratingDistribution,
      topTags: topTags,
    );
  }
}
