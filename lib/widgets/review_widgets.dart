import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/review_model.dart';
import '../services/review_service.dart';
import '../services/firebase_auth_service.dart';
import '../controllers/theme_service.dart';
import '../views/brokers/rate_review_dialog.dart';

class ReviewsSection extends StatelessWidget {
  final String userId;
  final String userType;
  final String userName;

  const ReviewsSection({
    Key? key,
    required this.userId,
    required this.userType,
    required this.userName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ReviewService>(
      init: ReviewService(),
      builder: (reviewService) {
        // Load reviews when widget builds - use a more immediate approach
        if (!reviewService.isLoading.value &&
            reviewService.reviewStats.value == null) {
          // Load reviews immediately, not in post-frame callback
          Future.microtask(() => reviewService.loadReviewsForUser(userId));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildReviewsHeader(reviewService),
            const SizedBox(height: 16),
            Obx(() => reviewService.reviewStats.value != null
                ? _buildReviewStats(reviewService.reviewStats.value!)
                : const SizedBox()),
            const SizedBox(height: 16),
            _buildReviewsList(reviewService),
          ],
        );
      },
    );
  }

  Widget _buildReviewsHeader(ReviewService reviewService) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Reviews & Ratings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: ThemeService.textColor,
          ),
        ),
        Obx(() {
          final canReview = reviewService.canReviewUser(userId);
          final userData = Get.find<FirebaseAuthService>().currentUserData;

          // Get current user ID for comparison
          final currentUserId = userData['uid'] ?? userData['id'];
          final isOwnProfile = currentUserId != null && currentUserId == userId;

          // Only show review button if user can review (not own profile and authenticated)
          return (canReview && !isOwnProfile)
              ? Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: ElevatedButton.icon(
                    onPressed: () => _showReviewDialog(reviewService),
                    icon: const Icon(Icons.rate_review, size: 18),
                    label: Text('Write Review'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeService.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                )
              : const SizedBox();
        }),
      ],
    );
  }

  Widget _buildReviewStats(ReviewStats stats) {
    if (stats.totalReviews == 0) {
      // Check if this is the user's own profile
      final userData = Get.find<FirebaseAuthService>().currentUserData;
      final currentUserId = userData['uid'] ?? userData['id'];
      final isOwnProfile = currentUserId != null && currentUserId == userId;

      return Card(
        color: ThemeService.cardColor,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                Icons.rate_review_outlined,
                size: 48,
                color: ThemeService.textColor.withOpacity(0.4),
              ),
              const SizedBox(height: 12),
              Text(
                'No reviews yet',
                style: TextStyle(
                  color: ThemeService.textColor.withOpacity(0.8),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isOwnProfile
                    ? 'Reviews from other users will appear here'
                    : 'Be the first to leave a review for $userName',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ThemeService.textColor.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              if (!isOwnProfile) ...[
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _showReviewDialog(Get.find<ReviewService>()),
                  icon: const Icon(Icons.star, size: 20),
                  label: Text('Write First Review'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeService.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 2,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Card(
      color: ThemeService.cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Rating summary
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        stats.averageRating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.textColor,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return Icon(
                            index < stats.averageRating.floor()
                                ? Icons.star
                                : index < stats.averageRating
                                    ? Icons.star_half
                                    : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${stats.totalReviews} reviews',
                        style: TextStyle(
                          color: ThemeService.textColor.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // Rating distribution
                Expanded(
                  flex: 3,
                  child: Column(
                    children: List.generate(5, (index) {
                      final star = 5 - index;
                      final count = stats.ratingDistribution[star] ?? 0;
                      final percentage = stats.totalReviews > 0
                          ? count / stats.totalReviews
                          : 0.0;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              '$star',
                              style: TextStyle(
                                fontSize: 12,
                                color: ThemeService.textColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.star, size: 12, color: Colors.amber),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: percentage,
                                backgroundColor: ThemeService.isDarkMode
                                    ? Colors.grey[800]
                                    : Colors.grey[300],
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.amber),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 12,
                                color: ThemeService.textColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
            if (stats.topTags.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Most Mentioned',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: ThemeService.textColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: stats.topTags.map((tag) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: ThemeService.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ThemeService.primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeService.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsList(ReviewService reviewService) {
    return Obx(() {
      if (reviewService.isLoading.value) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (reviewService.reviews.isEmpty) {
        return const SizedBox(); // Don't show anything - stats section handles empty state
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reviews',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: ThemeService.textColor,
            ),
          ),
          const SizedBox(height: 12),
          ...reviewService.reviews.map((review) => ReviewCard(review: review)),
        ],
      );
    });
  }

  void _showReviewDialog(ReviewService reviewService) {
    showDialog(
      context: Get.context!,
      builder: (context) => RateReviewDialog(
        userId: userId,
        userType: userType,
        onSubmit: () {
          // Refresh the reviews after submission
          reviewService.loadReviewsForUser(userId);
        },
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final Review review;

  const ReviewCard({Key? key, required this.review}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: ThemeService.cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: ThemeService.isDarkMode
                      ? Colors.grey[800]
                      : Colors.grey[200],
                  backgroundImage: review.reviewerImageUrl.isNotEmpty
                      ? CachedNetworkImageProvider(review.reviewerImageUrl)
                      : null,
                  child: review.reviewerImageUrl.isEmpty
                      ? Icon(
                          Icons.person,
                          size: 20,
                          color: ThemeService.isDarkMode
                              ? Colors.grey[300]
                              : Colors.grey[700],
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            review.reviewerName,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: ThemeService.textColor,
                              fontSize: 14,
                            ),
                          ),
                          if (review.isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: Colors.blue,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            return Icon(
                              index < review.rating.floor()
                                  ? Icons.star
                                  : index < review.rating
                                      ? Icons.star_half
                                      : Icons.star_border,
                              color: Colors.amber,
                              size: 14,
                            );
                          }),
                          const SizedBox(width: 8),
                          Text(
                            _formatDate(review.createdAt),
                            style: TextStyle(
                              color: ThemeService.textColor.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _showReviewOptions(context),
                  icon: Icon(
                    Icons.more_vert,
                    color: ThemeService.textColor.withOpacity(0.6),
                    size: 20,
                  ),
                ),
              ],
            ),
            if (review.comment.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                review.comment,
                style: TextStyle(
                  color: ThemeService.textColor,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
            if (review.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: review.tags.map((tag) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ThemeService.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: ThemeService.primaryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeService.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (review.imageUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: review.imageUrl!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 150,
                    color: ThemeService.isDarkMode
                        ? Colors.grey[800]
                        : Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 150,
                    color: ThemeService.isDarkMode
                        ? Colors.grey[800]
                        : Colors.grey[200],
                    child: const Center(child: Icon(Icons.error)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showReviewOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ThemeService.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.report),
              title: Text('Report Review'),
              onTap: () {
                Navigator.pop(context);
                _reportReview();
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: Text('Share Review'),
              onTap: () {
                Navigator.pop(context);
                _shareReview();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _reportReview() {
    // Show report dialog
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: Text('Report Review'),
        content: Text('Why are you reporting this review?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ReviewService.to.reportReview(review.id, 'Inappropriate content');
              Get.snackbar('Success', 'Review reported successfully');
            },
            child: Text('Report'),
          ),
        ],
      ),
    );
  }

  void _shareReview() {
    // Implement share functionality
    Get.snackbar('Share', 'Share functionality not implemented yet');
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
