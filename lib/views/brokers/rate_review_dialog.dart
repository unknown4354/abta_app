import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_service.dart';
import '../../services/review_service.dart';
import '../../services/profanity_filter_service.dart';

class RateReviewDialog extends StatefulWidget {
  final VoidCallback? onSubmit;
  final String? userId;
  final String? userType;
  const RateReviewDialog({
    Key? key,
    this.onSubmit,
    this.userId,
    this.userType,
  }) : super(key: key);

  @override
  State<RateReviewDialog> createState() => _RateReviewDialogState();
}

class _RateReviewDialogState extends State<RateReviewDialog> {
  int _rating = 5;
  final TextEditingController _controller = TextEditingController();
  final List<String> _tags = ['Polite', 'On Time', 'Genuine', 'Professional'];
  final Set<String> _selectedTags = {};
  // String? _imagePath; // For real image upload

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(24),
      backgroundColor: ThemeService.cardColor,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: MediaQuery.of(context).size.width - 48,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 24),
                    Text(
                      'Rate & Review',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        color: ThemeService.textColor,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                            color: ThemeService.primaryColor, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Star rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    5,
                    (i) => IconButton(
                      icon: Icon(
                        Icons.star,
                        color: i < _rating
                            ? Colors.amber
                            : ThemeService.isDarkMode
                                ? Colors.grey.shade700
                                : Colors.grey.shade300,
                        size: 36,
                      ),
                      onPressed: () => setState(() => _rating = i + 1),
                      splashRadius: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Feedback box
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: ThemeService.dividerColor),
                    borderRadius: BorderRadius.circular(16),
                    color: ThemeService.isDarkMode
                        ? Colors.grey.shade800
                        : Colors.white,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    controller: _controller,
                    minLines: 3,
                    maxLines: 4,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Write your feedback (optional)',
                      hintStyle: TextStyle(
                        color: ThemeService.isDarkMode
                            ? Colors.grey.shade500
                            : Colors.grey.shade600,
                      ),
                    ),
                    style: TextStyle(color: ThemeService.textColor),
                  ),
                ),
                const SizedBox(height: 12),
                // Tags
                Wrap(
                  spacing: 10,
                  children: _tags
                      .map(
                        (tag) => ChoiceChip(
                          label: Text(tag),
                          selected: _selectedTags.contains(tag),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedTags.add(tag);
                              } else {
                                _selectedTags.remove(tag);
                              }
                            });
                          },
                          selectedColor:
                              ThemeService.primaryColor.withOpacity(0.2),
                          backgroundColor: ThemeService.cardColor,
                          labelStyle: TextStyle(
                            color: _selectedTags.contains(tag)
                                ? ThemeService.primaryColor
                                : ThemeService.textColor,
                            fontWeight: FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: ThemeService.dividerColor),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                // Upload image
                GestureDetector(
                  onTap: () {
                    // Image picker implementation
                    _showImagePickerOptions(context);
                  },
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      border: Border.all(color: ThemeService.dividerColor),
                      borderRadius: BorderRadius.circular(16),
                      color: ThemeService.isDarkMode
                          ? Colors.grey.shade800
                          : Colors.grey.shade50,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.upload,
                          size: 32,
                          color: ThemeService.isDarkMode
                              ? Colors.grey.shade500
                              : Colors.grey.shade600,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Upload Image',
                          style: TextStyle(
                            fontSize: 13,
                            color: ThemeService.isDarkMode
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Share button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _submitReview(),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: ThemeService.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Share My Review',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    if (widget.userId == null || widget.userType == null) {
      Get.snackbar(
        'Error',
        'Missing user information',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return;
    }

    try {
      final reviewService = Get.find<ReviewService>();
      final profanityFilter = Get.find<ProfanityFilterService>();

      // Additional UI-level check to prevent self-reviews
      if (!reviewService.canReviewUser(widget.userId!)) {
        Get.snackbar(
          'Error',
          'You cannot review yourself or have already reviewed this user',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
        );
        return;
      }

      // Check for profanity before submitting
      final comment = _controller.text.trim();
      final profanityResult = profanityFilter.checkProfanity(comment);

      // Show warning dialog for inappropriate content
      if (profanityFilter.shouldWarnUser(profanityResult)) {
        final shouldProceed =
            await _showProfanityWarningDialog(profanityResult);
        if (!shouldProceed) return;
      }

      // Show loading indicator
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );

      final result = await reviewService.submitReview(
        revieweeId: widget.userId!,
        rating: _rating.toDouble(),
        comment: comment,
        tags: _selectedTags.toList(),
        userType: widget.userType!,
      );

      // Close loading dialog
      Get.back();

      if (result['success'] == true) {
        // Close review dialog
        Navigator.of(context).pop();

        // Call the onSubmit callback to refresh the reviews
        widget.onSubmit?.call();

        // Show success message with additional info if content was cleaned
        String successMessage =
            result['message'] ?? 'Review submitted successfully!';
        if (result['wasContentCleaned'] == true) {
          successMessage +=
              '\n(Some content was automatically cleaned for appropriateness)';
        }

        Get.snackbar(
          'Success',
          successMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // Small delay to ensure UI updates properly
        await Future.delayed(const Duration(milliseconds: 500));

        // Force refresh of reviews for this user
        await reviewService.loadReviewsForUser(widget.userId!);

        debugPrint('✅ Review submitted and UI refreshed');
      } else {
        // Handle different types of errors
        final errorType = result['errorType'] ?? 'unknown';
        final errorMessage =
            result['error'] ?? 'Failed to submit review. Please try again.';

        if (errorType == 'content_blocked') {
          // Show content blocked dialog with suggestions
          _showContentBlockedDialog(result);
        } else {
          Get.snackbar(
            'Error',
            errorMessage,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.8),
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      // Close loading dialog if still open
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      Get.snackbar(
        'Error',
        'Failed to submit review: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      debugPrint('❌ Error submitting review: $e');
    }
  }

  void _showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Photo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                // Here you would implement camera functionality
                // For now, just show a message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Camera feature coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                // Here you would implement gallery selection
                // For now, just show a message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gallery feature coming soon')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Show warning dialog for inappropriate content
  Future<bool> _showProfanityWarningDialog(
      ProfanityResult profanityResult) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.warning, color: Colors.orange),
                SizedBox(width: 8),
                Text('Content Warning'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your review may contain inappropriate content. Please review your message before submitting.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                if (profanityResult.suggestions.isNotEmpty) ...[
                  const Text(
                    'Suggestions:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...profanityResult.suggestions.map((suggestion) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• '),
                            Expanded(child: Text(suggestion)),
                          ],
                        ),
                      )),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Edit Review'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Submit Anyway'),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Show dialog when content is blocked
  void _showContentBlockedDialog(Map<String, dynamic> result) {
    final profanityResult = result['profanityResult'] as ProfanityResult?;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.block, color: Colors.red),
            SizedBox(width: 8),
            Text('Content Blocked'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result['error'] ??
                  'Your review contains inappropriate content that cannot be posted.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            if (profanityResult?.suggestions.isNotEmpty == true) ...[
              const Text(
                'Please revise your review:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...profanityResult!.suggestions.map((suggestion) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(child: Text(suggestion)),
                      ],
                    ),
                  )),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeService.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Edit Review'),
          ),
        ],
      ),
    );
  }
}
