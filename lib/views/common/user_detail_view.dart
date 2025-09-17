import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../controllers/theme_service.dart';
import '../../models/user_type.dart';
import '../../widgets/review_widgets.dart';
import '../../services/review_service.dart';
import '../../services/user_favorites_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../themes/app_theme.dart';
import '../../utils/security_utils.dart';

class UserDetailView extends StatefulWidget {
  final Map<String, dynamic> userData;

  const UserDetailView({
    Key? key,
    required this.userData,
  }) : super(key: key);

  @override
  State<UserDetailView> createState() => _UserDetailViewState();
}

class _UserDetailViewState extends State<UserDetailView> {
  // Observable for actual database rating
  final RxDouble _actualDatabaseRating = 0.0.obs;

  @override
  void initState() {
    super.initState();
    // Fetch actual rating from database on init
    _fetchActualRatingFromDatabase();
  }

  // Fetch actual rating from Firebase database
  Future<void> _fetchActualRatingFromDatabase() async {
    try {
      final userId = widget.userData['id'] ??
          widget.userData['userId'] ??
          widget.userData['uid'];
      if (userId == null) return;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;
        final actualRating = data['rating'];

        if (actualRating != null) {
          double newRating = 0.0;
          if (actualRating is num) {
            newRating = actualRating.toDouble();
          } else if (actualRating is String) {
            newRating = double.tryParse(actualRating) ?? 0.0;
          }

          _actualDatabaseRating.value = newRating;

          // Update the local userData to reflect actual database value
          widget.userData['rating'] = newRating;

          // Force a UI refresh by calling setState
          if (mounted) {
            setState(() {});
          }
        }
      }
    } catch (e) {
      // Silent fallback on error
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize services
    final reviewService = Get.put(ReviewService());

    final userType = _getUserType();
    final theme = _getThemeForUserType(userType);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(theme),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Make profile header reactive to rating changes
                Obx(() {
                  // Listen to review stats changes and actual database rating
                  reviewService.reviewStats.value;
                  _actualDatabaseRating.value;
                  return _buildProfileHeader(theme, reviewService);
                }),
                _buildQuickActions(theme),
                // Make stats section reactive to rating changes
                Obx(() {
                  // Listen to review stats changes and actual database rating
                  reviewService.reviewStats.value;
                  _actualDatabaseRating.value;
                  return _buildStatsSection(theme, reviewService);
                }),
                _buildInformationSections(theme),
                _buildContactSection(theme),
                _buildReviewsSection(),
                // Bottom safe area padding
                SizedBox(height: MediaQuery.of(context).padding.bottom + 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  UserType _getUserType() {
    final userTypeString =
        widget.userData['userType']?.toString() ?? 'UserType.driver';
    return UserType.values.firstWhere(
      (type) => type.toString() == userTypeString,
      orElse: () => UserType.driver,
    );
  }

  Map<String, Color> _getThemeForUserType(UserType userType) {
    switch (userType) {
      case UserType.driver:
        return {
          'primary': ThemeService.getThemedColor(
            lightColor: AppColors.driverPrimary,
            darkColor: AppColors.driverPrimaryDark,
          ),
          'gradient1': ThemeService.getThemedColor(
            lightColor: AppColors.driverGradient1,
            darkColor: AppColors.driverGradient1Dark,
          ),
          'gradient2': ThemeService.getThemedColor(
            lightColor: AppColors.driverGradient2,
            darkColor: AppColors.driverGradient2Dark,
          ),
          'accent': ThemeService.getThemedColor(
            lightColor: AppColors.driverAccent,
            darkColor: AppColors.driverAccentDark,
          ),
        };
      case UserType.fleetOwner:
        return {
          'primary': ThemeService.getThemedColor(
            lightColor: AppColors.fleetOwnerPrimary,
            darkColor: AppColors.fleetOwnerPrimaryDark,
          ),
          'gradient1': ThemeService.getThemedColor(
            lightColor: AppColors.fleetOwnerGradient1,
            darkColor: AppColors.fleetOwnerGradient1Dark,
          ),
          'gradient2': ThemeService.getThemedColor(
            lightColor: AppColors.fleetOwnerGradient2,
            darkColor: AppColors.fleetOwnerGradient2Dark,
          ),
          'accent': ThemeService.getThemedColor(
            lightColor: AppColors.fleetOwnerAccent,
            darkColor: AppColors.fleetOwnerAccentDark,
          ),
        };
      case UserType.broker:
        return {
          'primary': ThemeService.getThemedColor(
            lightColor: AppColors.brokerPrimary,
            darkColor: AppColors.brokerPrimaryDark,
          ),
          'gradient1': ThemeService.getThemedColor(
            lightColor: AppColors.brokerGradient1,
            darkColor: AppColors.brokerGradient1Dark,
          ),
          'gradient2': ThemeService.getThemedColor(
            lightColor: AppColors.brokerGradient2,
            darkColor: AppColors.brokerGradient2Dark,
          ),
          'accent': ThemeService.getThemedColor(
            lightColor: AppColors.brokerAccent,
            darkColor: AppColors.brokerAccentDark,
          ),
        };
      case UserType.transporter:
        return {
          'primary': ThemeService.getThemedColor(
            lightColor: AppColors.transporterPrimary,
            darkColor: AppColors.transporterPrimaryDark,
          ),
          'gradient1': ThemeService.getThemedColor(
            lightColor: AppColors.transporterGradient1,
            darkColor: AppColors.transporterGradient1Dark,
          ),
          'gradient2': ThemeService.getThemedColor(
            lightColor: AppColors.transporterGradient2,
            darkColor: AppColors.transporterGradient2Dark,
          ),
          'accent': ThemeService.getThemedColor(
            lightColor: AppColors.transporterAccent,
            darkColor: AppColors.transporterAccentDark,
          ),
        };
    }
  }

  Widget _buildSliverAppBar(Map<String, Color> theme) {
    return SliverAppBar(
      expandedHeight: 80,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: theme['primary'],
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: ThemeService.onPrimaryColor),
        onPressed: () => Get.back(),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.share, color: ThemeService.onPrimaryColor),
          onPressed: () => _shareProfile(),
        ),
        _buildFavoriteButton(),
        // Add some padding for safe area on the right
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFavoriteButton() {
    try {
      if (Get.isRegistered<UserFavoritesService>()) {
        final favoritesService = Get.find<UserFavoritesService>();
        final userId = widget.userData['id'] ??
            widget.userData['userId'] ??
            widget.userData['uid'] ??
            'unknown';

        return Obx(() {
          final isFavorite = favoritesService.isFavorite(userId);
          return IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : ThemeService.onPrimaryColor,
            ),
            onPressed: () => _toggleFavorite(),
          );
        });
      } else {
        // Service not registered, return static button
        return IconButton(
          icon: Icon(
            Icons.favorite_border,
            color: ThemeService.onPrimaryColor,
          ),
          onPressed: () => _toggleFavorite(),
        );
      }
    } catch (e) {
      // Fallback if UserFavoritesService is not available
      debugPrint('Error accessing UserFavoritesService: $e');
      return IconButton(
        icon: Icon(
          Icons.favorite_border,
          color: ThemeService.onPrimaryColor,
        ),
        onPressed: () => _toggleFavorite(),
      );
    }
  }

  Widget _buildProfileHeader(
      Map<String, Color> theme, ReviewService reviewService) {
    final name = widget.userData['fullName'] ??
        widget.userData['name'] ??
        'Unknown User';
    final userType = _getUserType();
    final rating = _getRating(reviewService);
    final isVerified = widget.userData['verificationStatus'] == 'verified' ||
        widget.userData['phoneVerified'] == true;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Profile Image
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ThemeService.surfaceColor, width: 3),
              boxShadow: [
                BoxShadow(
                  color: ThemeService.shadowColor.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildProfileImage(theme, userType),
          ),

          const SizedBox(height: 16),

          // Name and Location
          Text(
            name,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: ThemeService.onSurfaceColor,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 4),

          // Location subtitle
          if (widget.userData['location'] != null &&
              widget.userData['location'].toString().isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: ThemeService.onSurfaceVariantColor,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.userData['location'].toString(),
                  style: TextStyle(
                    fontSize: 16,
                    color: ThemeService.onSurfaceVariantColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 8),

          // User Roles Display
          _buildUserRolesBadges(theme),

          const SizedBox(height: 12),

          // Rating and Verification
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (rating > 0) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: ThemeService.getThemedColor(
                      lightColor:
                          AppColors.ratingBackground.withValues(alpha: 0.3),
                      darkColor:
                          AppColors.ratingBackgroundDark.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: ThemeService.getThemedColor(
                          lightColor: AppColors.ratingGold,
                          darkColor: AppColors.ratingGoldDark,
                        ),
                        width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star,
                          color: ThemeService.getThemedColor(
                            lightColor: AppColors.ratingGold,
                            darkColor: AppColors.ratingGoldDark,
                          ),
                          size: 18),
                      const SizedBox(width: 6),
                      Text(
                        rating.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ThemeService.getThemedColor(
                            lightColor: AppColors.ratingGold,
                            darkColor: AppColors.ratingGoldDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isVerified) const SizedBox(width: 12),
              ],
              if (isVerified) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: ThemeService.getThemedColor(
                      lightColor: Colors.green.withValues(alpha: 0.1),
                      darkColor: const Color(0xFFE8F5E8).withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: ThemeService.getThemedColor(
                          lightColor: Colors.green,
                          darkColor: const Color(0xFF4CAF50),
                        ),
                        width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified,
                        color: ThemeService.getThemedColor(
                          lightColor: Colors.green[700]!,
                          darkColor: const Color(0xFF4CAF50),
                        ),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 14,
                          color: ThemeService.getThemedColor(
                            lightColor: Colors.green[700]!,
                            darkColor: const Color(0xFF4CAF50),
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(Map<String, Color> theme) {
    final phone = widget.userData['phoneNumber'] ?? widget.userData['phone'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // First row - Call, WhatsApp, Message
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.phone,
                  label: 'Call',
                  color: ThemeService.getThemedColor(
                    lightColor: AppColors.callAction,
                    darkColor: AppColors.callActionDark,
                  ),
                  onPressed: () => _makePhoneCall(phone),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: FontAwesomeIcons.whatsapp,
                  label: 'WhatsApp',
                  color: ThemeService.getThemedColor(
                    lightColor: AppColors.whatsappAction,
                    darkColor: AppColors.whatsappActionDark,
                  ),
                  onPressed: () => _openWhatsApp(phone),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.message,
                  label: 'Message',
                  color: theme['primary']!,
                  onPressed: () => _sendMessage(phone),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: ThemeService.onPrimaryColor,
        elevation: 2,
        shadowColor: color.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(
      Map<String, Color> theme, ReviewService reviewService) {
    final userType = _getUserType();
    final stats = _getStatsForUserType(userType, reviewService);

    if (stats.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme['primary']!.withValues(alpha: 0.1),
            theme['primary']!.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme['primary']!.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: stats.map((stat) {
          return Expanded(
            child: Column(
              children: [
                Text(
                  stat['value']!,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: theme['primary'],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stat['label']!,
                  style: TextStyle(
                    fontSize: 12,
                    color: ThemeService.onSurfaceVariantColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInformationSections(Map<String, Color> theme) {
    final userType = _getUserType();
    final sections = _getInformationSections(userType);

    return Column(
      children: sections.map((section) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ThemeService.shadowColor.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme['primary']!.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme['primary']!.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        section['icon'] as IconData,
                        color: theme['primary'],
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      section['title'] as String,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ThemeService.onSurfaceColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Section Content
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: (section['fields'] as List<Map<String, dynamic>>)
                      .where((field) =>
                          field['value'] != null &&
                          field['value'].toString().isNotEmpty &&
                          field['value'] != 'N/A' &&
                          field['value'] != 'Not specified' &&
                          field['value'] != 'Not provided')
                      .map((field) => _buildInfoRow(
                            field['icon'] as IconData,
                            field['label'] as String,
                            field['value'].toString(),
                            theme,
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoRow(
      IconData icon, String label, String value, Map<String, Color> theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: theme['accent']!.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 14, color: theme['primary']),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: ThemeService.onSurfaceVariantColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: ThemeService.onSurfaceColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(Map<String, Color> theme) {
    final phone = widget.userData['phoneNumber'] ?? widget.userData['phone'];
    final email = widget.userData['email'];
    final address = widget.userData['homeAddress'] ??
        widget.userData['address'] ??
        widget.userData['businessAddress'];

    final contactFields = <Map<String, dynamic>>[];

    if (phone?.isNotEmpty == true) {
      contactFields.add({
        'icon': Icons.phone,
        'label': 'Phone Number',
        'value': phone,
        'action': () => _makePhoneCall(phone),
      });
    }

    if (email?.isNotEmpty == true) {
      contactFields.add({
        'icon': Icons.email,
        'label': 'Email Address',
        'value': email,
        'action': () => _sendEmail(email),
      });
    }

    if (address?.isNotEmpty == true) {
      contactFields.add({
        'icon': Icons.location_on,
        'label': 'Address',
        'value': address,
        'action': null,
      });
    }

    if (contactFields.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ThemeService.shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme['primary']!.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme['primary']!.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.contact_phone,
                    color: theme['primary'],
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Contact Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
              ],
            ),
          ),

          // Contact Fields
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: contactFields.map((field) {
                return InkWell(
                  onTap: field['action'],
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme['accent']!.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            field['icon'] as IconData,
                            size: 14,
                            color: theme['primary'],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                field['label'] as String,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ThemeService.onSurfaceVariantColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                field['value'] as String,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: ThemeService.onSurfaceColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (field['action'] != null)
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: ThemeService.onSurfaceVariantColor,
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    final userId = widget.userData['id'] ??
        widget.userData['userId'] ??
        widget.userData['uid'];
    final userName = widget.userData['fullName'] ??
        widget.userData['name'] ??
        'Unknown User';
    final userType = _getUserType();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ReviewsSection(
        userId: userId ?? 'demo_${userType.name}_${userName.hashCode}',
        userType: userType.name,
        userName: userName,
      ),
    );
  }

  // Helper methods
  IconData _getUserTypeIcon(UserType userType) {
    switch (userType) {
      case UserType.driver:
        return Icons.drive_eta;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.handshake;
      case UserType.transporter:
        return Icons.local_shipping;
    }
  }

  Color _getStandardRoleColor(UserType userType) {
    switch (userType) {
      case UserType.driver:
        return const Color(0xFFEA580C); // Orange
      case UserType.fleetOwner:
        return const Color(0xFF2563EB); // Blue
      case UserType.broker:
        return const Color(0xFF0D9488); // Teal
      case UserType.transporter:
        return const Color(0xFF7C3AED); // Purple
    }
  }

  double _getRating([ReviewService? reviewService]) {
    // Prioritize actual database rating if available
    if (_actualDatabaseRating.value > 0) {
      return _actualDatabaseRating.value;
    }

    // Next, try to get rating from review stats if available and valid
    if (reviewService?.reviewStats.value != null) {
      final avgRating = reviewService!.reviewStats.value!.averageRating;
      final totalReviews = reviewService.reviewStats.value!.totalReviews;
      if (totalReviews > 0) {
        return avgRating;
      }
    }

    // Fallback to cached user data rating (least priority)
    final rating = widget.userData['rating'];
    if (rating is num) return rating.toDouble();
    if (rating is String) return double.tryParse(rating) ?? 0.0;
    return 0.0;
  }

  Widget _buildProfileImage(Map<String, Color> theme, UserType userType) {
    final profileImageUrl = widget.userData['profilePhoto'] ??
        widget.userData['profilePhotoUrl'] ??
        widget.userData['profileImage'] ??
        widget.userData['avatar'] ??
        widget.userData['photo'] ??
        widget.userData['imageUrl'] ??
        widget.userData['picture'] ??
        widget.userData['profilePhotoUrl'];

    if (profileImageUrl != null && profileImageUrl.toString().isNotEmpty) {
      return Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              theme['primary']!.withValues(alpha: 0.3),
              theme['primary']!.withValues(alpha: 0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(6),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: profileImageUrl.toString(),
            width: 140,
            height: 140,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme['primary']!.withValues(alpha: 0.1),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(theme['primary']!),
                ),
              ),
            ),
            errorWidget: (context, url, error) =>
                _buildDefaultAvatar(theme, userType),
          ),
        ),
      );
    } else {
      return _buildDefaultAvatar(theme, userType);
    }
  }

  Widget _buildDefaultAvatar(Map<String, Color> theme, UserType userType) {
    final name = widget.userData['fullName'] ??
        widget.userData['name'] ??
        'Unknown User';
    final initials = _getInitials(name);

    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            theme['gradient1']!,
            theme['gradient2']!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: theme['primary']!.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 42,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  Widget _buildUserRolesBadges(Map<String, Color> theme) {
    final userRoles = widget.userData['userRoles'] as List<dynamic>?;
    final selectedRoles = widget.userData['selectedRoles'] as List<dynamic>?;

    // Determine which roles to display
    List<UserType> rolesToShow = [];

    // Debug: Let's see what data we have
    debugPrint('🔍 UserRoles data: $userRoles');
    debugPrint('🔍 SelectedRoles data: $selectedRoles');

    if (userRoles != null && userRoles.isNotEmpty) {
      // Handle both formats: ["driver", "fleetOwner"] and ["UserType.driver", "UserType.fleetOwner"]
      for (var role in userRoles) {
        final roleString = role.toString();
        UserType? userType;

        // Try to match by full enum string first (e.g., "UserType.driver")
        try {
          userType = UserType.values.firstWhere(
            (type) => type.toString() == roleString,
          );
        } catch (e) {
          // If not found, try to match by name only (e.g., "driver")
          try {
            userType = UserType.values.firstWhere(
              (type) => type.name == roleString,
            );
          } catch (e) {
            userType = null;
          }
        }

        if (userType != null && !rolesToShow.contains(userType)) {
          rolesToShow.add(userType);
        }
      }
    } else if (selectedRoles != null && selectedRoles.isNotEmpty) {
      // Parse selectedRoles (format: ["driver", "fleetOwner"])
      for (var role in selectedRoles) {
        final roleString = role.toString();
        UserType? userType;
        try {
          userType = UserType.values.firstWhere(
            (type) => type.name == roleString,
          );
        } catch (e) {
          userType = null;
        }
        if (userType != null && !rolesToShow.contains(userType)) {
          rolesToShow.add(userType);
        }
      }
    }

    // If no roles found, fallback to single userType
    if (rolesToShow.isEmpty) {
      rolesToShow.add(_getUserType());
    }

    debugPrint(
        '🔍 Final roles to show: ${rolesToShow.map((r) => r.name).toList()}');

    // If only one role, show as single badge
    if (rolesToShow.length == 1) {
      final userType = rolesToShow.first;
      final roleColor = _getStandardRoleColor(userType);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              roleColor.withValues(alpha: 0.15),
              roleColor.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: roleColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: roleColor.withValues(alpha: 0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getUserTypeIcon(userType), color: roleColor, size: 16),
            const SizedBox(width: 8),
            Text(
              userType.displayName,
              style: TextStyle(
                color: roleColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      );
    }

    // Multiple roles - show as enhanced chips
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: rolesToShow.map((userType) {
        final roleColor = _getStandardRoleColor(userType);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                roleColor.withValues(alpha: 0.15),
                roleColor.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: roleColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: roleColor.withValues(alpha: 0.12),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_getUserTypeIcon(userType), color: roleColor, size: 14),
              const SizedBox(width: 6),
              Text(
                userType.displayName,
                style: TextStyle(
                  color: roleColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<Map<String, String>> _getStatsForUserType(UserType userType,
      [ReviewService? reviewService]) {
    final stats = <Map<String, String>>[];

    switch (userType) {
      case UserType.driver:
        final experience = widget.userData['drivingExperience']?.toString() ??
            widget.userData['yearsInTransport']?.toString() ??
            widget.userData['experience']?.toString();
        final trips = widget.userData['totalTrips']?.toString() ?? '0';
        final rating = _getRating(reviewService);

        if (experience != null && experience != '0') {
          stats.add({'value': experience, 'label': 'Years Experience'});
        }
        if (trips != '0') {
          stats.add({'value': trips, 'label': 'Total Trips'});
        }
        if (rating > 0) {
          stats.add({'value': rating.toStringAsFixed(1), 'label': 'Rating'});
        }
        break;

      case UserType.fleetOwner:
        final fleetSize = widget.userData['numberOfTrucks']?.toString() ??
            widget.userData['fleetSize']?.toString();
        final experience = widget.userData['yearsInTransport']?.toString() ??
            widget.userData['experience']?.toString();
        final rating = _getRating(reviewService);

        if (fleetSize != null && fleetSize != '0') {
          stats.add({'value': fleetSize, 'label': 'Fleet Size'});
        }
        if (experience != null && experience != '0') {
          stats.add({'value': experience, 'label': 'Years Experience'});
        }
        if (rating > 0) {
          stats.add({'value': rating.toStringAsFixed(1), 'label': 'Rating'});
        }
        break;

      case UserType.broker:
      case UserType.transporter:
        final experience = widget.userData['yearsInTransport']?.toString() ??
            widget.userData['experience']?.toString();
        final rating = _getRating(reviewService);
        final trips = widget.userData['totalTrips']?.toString() ?? '0';

        if (experience != null && experience != '0') {
          stats.add({'value': experience, 'label': 'Years Experience'});
        }
        if (trips != '0') {
          stats.add({'value': trips, 'label': 'Total Jobs'});
        }
        if (rating > 0) {
          stats.add({'value': rating.toStringAsFixed(1), 'label': 'Rating'});
        }
        break;
    }

    return stats;
  }

  List<Map<String, dynamic>> _getInformationSections(UserType userType) {
    switch (userType) {
      case UserType.driver:
        return [
          {
            'title': 'Professional Details',
            'icon': Icons.work,
            'fields': [
              {
                'icon': Icons.badge,
                'label': 'License Number',
                'value': _maskIdValue(
                    'License Number',
                    widget.userData['drivingLicenseNumber'] ??
                        widget.userData['licenseNumber']),
              },
              {
                'icon': FontAwesomeIcons.truck,
                'label': 'Vehicle Types',
                'value': _formatList(widget.userData['truckTypePreference']) ??
                    widget.userData['vehicleType'],
              },
              {
                'icon': Icons.verified_user,
                'label': 'Police Verification',
                'value': widget.userData['policeVerification'] == true
                    ? 'Yes'
                    : widget.userData['policeVerification'] == false
                        ? 'No'
                        : widget.userData['policeVerification'],
              },
              {
                'icon': Icons.check_circle,
                'label': 'Verification Status',
                'value': _formatVerificationStatus(
                    widget.userData['verificationStatus']),
              },
            ],
          },
          {
            'title': 'Personal Information',
            'icon': Icons.person,
            'fields': [
              {
                'icon': Icons.language,
                'label': 'Languages Spoken',
                'value': _formatList(widget.userData['languagesSpoken']),
              },
              {
                'icon': Icons.info,
                'label': 'How they heard about us',
                'value': widget.userData['hearAboutUs'],
              },
            ],
          },
        ];

      case UserType.fleetOwner:
        return [
          {
            'title': 'Business Details',
            'icon': Icons.business,
            'fields': [
              {
                'icon': Icons.business,
                'label': 'Company Name',
                'value': widget.userData['companyName'],
              },
              {
                'icon': FontAwesomeIcons.truck,
                'label': 'Fleet Size',
                'value': widget.userData['numberOfTrucks']?.toString() ??
                    widget.userData['fleetSize']?.toString(),
              },
              {
                'icon': Icons.category,
                'label': 'Vehicle Types',
                'value': _formatList(widget.userData['vehicleTypesOwned']),
              },
              {
                'icon': Icons.receipt,
                'label': 'GST Number',
                'value':
                    _maskIdValue('GST Number', widget.userData['gstNumber']),
              },
              {
                'icon': Icons.credit_card,
                'label': 'PAN Number',
                'value':
                    _maskIdValue('PAN Number', widget.userData['panNumber']),
              },
              {
                'icon': Icons.domain_verification,
                'label': 'Business Registration',
                'value': _maskIdValue('Business Registration',
                    widget.userData['businessRegistrationNumber']),
              },
            ],
          },
          {
            'title': 'Operations',
            'icon': Icons.map,
            'fields': [
              {
                'icon': Icons.location_city,
                'label': 'Branch Offices',
                'value': _formatList(widget.userData['branchOffices']),
              },
              {
                'icon': Icons.check_circle,
                'label': 'Verification Status',
                'value': _formatVerificationStatus(
                    widget.userData['verificationStatus']),
              },
            ],
          },
        ];

      case UserType.broker:
        return [
          {
            'title': 'Business Details',
            'icon': Icons.handshake,
            'fields': [
              {
                'icon': Icons.badge,
                'label': 'Broker License',
                'value': _maskIdValue(
                    'Broker License', widget.userData['brokerLicenseNumber']),
              },
              {
                'icon': FontAwesomeIcons.truck,
                'label': 'Vehicle Types Handled',
                'value': _formatList(widget.userData['vehicleTypesHandled']),
              },
              {
                'icon': Icons.location_on,
                'label': 'Operating Areas',
                'value': _formatList(widget.userData['operatingAreas']),
              },
            ],
          },
        ];

      case UserType.transporter:
        return [
          {
            'title': 'Business Details',
            'icon': Icons.local_shipping,
            'fields': [
              {
                'icon': Icons.business,
                'label': 'Company Name',
                'value': widget.userData['companyName'],
              },
              {
                'icon': Icons.badge,
                'label': 'Transport License',
                'value': _maskIdValue('Transport License',
                    widget.userData['transportLicenseNumber']),
              },
              {
                'icon': Icons.receipt,
                'label': 'GST Number',
                'value':
                    _maskIdValue('GST Number', widget.userData['gstNumber']),
              },
              {
                'icon': Icons.map,
                'label': 'Operating States',
                'value': _formatList(widget.userData['operatingStates']),
              },
              {
                'icon': Icons.inventory,
                'label': 'Cargo Types',
                'value': _formatList(widget.userData['cargoTypes']),
              },
              {
                'icon': Icons.scale,
                'label': 'Max Load Capacity',
                'value': widget.userData['maxLoadCapacity']?.toString() != null
                    ? '${widget.userData['maxLoadCapacity']} tons'
                    : null,
              },
            ],
          },
        ];
    }
  }

  String? _formatList(dynamic list) {
    if (list == null) return null;
    if (list is List) {
      if (list.isEmpty) return null;
      return list.join(', ');
    }
    return list.toString();
  }

  String? _formatVerificationStatus(dynamic status) {
    if (status == null) return null;
    switch (status.toString().toLowerCase()) {
      case 'verified':
        return 'Verified ✓';
      case 'in_review':
        return 'In Review';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      default:
        return status.toString();
    }
  }

  /// Masks ID numbers for public profile viewing
  String? _maskIdValue(String fieldLabel, dynamic value) {
    if (value == null || value.toString().isEmpty) return null;

    // Check if this field should be masked
    if (SecurityUtils.shouldMaskField(fieldLabel)) {
      // Use formatted masking for better readability
      return SecurityUtils.maskIdNumberFormatted(value.toString());
    }

    return value.toString();
  }

  // Action methods
  void _shareProfile() {
    _shareUserProfile();
  }

  Future<void> _shareUserProfile() async {
    try {
      final name = widget.userData['fullName'] ??
          widget.userData['name'] ??
          'Professional';
      final userType = _getUserType();
      final phone = widget.userData['phoneNumber'] ?? widget.userData['phone'];
      final location =
          widget.userData['location'] ?? widget.userData['homeLocation'];
      final rating = widget.userData['rating'];

      final StringBuffer text = StringBuffer();

      text.writeln('🚛 *ABTA Professional Profile*');
      text.writeln('━━━━━━━━━━━━━━━━━━━━');
      text.writeln();
      text.writeln('👤 *Name:* $name');
      text.writeln('💼 *Type:* ${userType.displayName}');

      if (phone?.isNotEmpty == true) {
        text.writeln('📞 *Phone:* $phone');
      }

      if (location?.isNotEmpty == true) {
        text.writeln('📍 *Location:* $location');
      }

      if (rating != null && rating > 0) {
        final ratingValue = rating is num
            ? rating.toDouble()
            : double.tryParse(rating.toString()) ?? 0.0;
        if (ratingValue > 0) {
          text.writeln('⭐ *Rating:* ${ratingValue.toStringAsFixed(1)}/5.0');
        }
      }

      text.writeln();
      text.writeln('🔗 *Shared via ABTA App*');
      text.writeln('All Bharatiya Transport Association');

      await Share.share(
        text.toString(),
        subject: 'Check out this profile on ABTA',
      );

      Get.snackbar(
        'Profile Shared',
        'Profile shared successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.share, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Error sharing profile: $e');
      Get.snackbar(
        'Share Failed',
        'Failed to share profile. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }

  void _toggleFavorite() {
    try {
      final favoritesService = Get.find<UserFavoritesService>();
      final userId = widget.userData['id'] ??
          widget.userData['userId'] ??
          widget.userData['uid'] ??
          'unknown_${DateTime.now().millisecondsSinceEpoch}';
      final userName = widget.userData['fullName'] ??
          widget.userData['name'] ??
          'Unknown User';

      favoritesService.toggleFavorite(userId, userName);
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      Get.snackbar(
        'Service Unavailable',
        'Favorites feature is currently unavailable. Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.warning, color: Colors.white),
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _makePhoneCall(String? phone) async {
    if (phone?.isNotEmpty == true) {
      try {
        // Clean the phone number (remove any spaces, dashes, etc.)
        String cleanPhone = phone!.replaceAll(RegExp(r'[^\d+]'), '');

        // Add +91 prefix if not present for Indian numbers
        if (!cleanPhone.startsWith('+') && cleanPhone.length == 10) {
          cleanPhone = '+91$cleanPhone';
        }

        final Uri phoneUri = Uri(scheme: 'tel', path: cleanPhone);

        if (await canLaunchUrl(phoneUri)) {
          await launchUrl(phoneUri);
          Get.snackbar(
            'Calling',
            'Opening phone app to call $cleanPhone',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withValues(alpha: 0.8),
            colorText: Colors.white,
            icon: const Icon(Icons.phone, color: Colors.white),
            duration: const Duration(seconds: 2),
          );
        } else {
          throw 'Could not launch phone app';
        }
      } catch (e) {
        debugPrint('Error launching phone call: $e');
        Get.snackbar(
          'Call Failed',
          'Could not open phone app. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.error, color: Colors.white),
        );
      }
    } else {
      Get.snackbar(
        'Error',
        'Phone number not available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }

  Future<void> _openWhatsApp(String? phone) async {
    if (phone?.isNotEmpty == true) {
      try {
        // Clean the phone number (remove any spaces, dashes, etc.)
        String cleanPhone = phone!.replaceAll(RegExp(r'[^\d+]'), '');

        // Add +91 prefix if not present for Indian numbers
        if (!cleanPhone.startsWith('+') && cleanPhone.length == 10) {
          cleanPhone = '+91$cleanPhone';
        }

        // Remove + for WhatsApp URL (WhatsApp expects numbers without +)
        String whatsappPhone = cleanPhone.replaceAll('+', '');

        final Uri whatsappUri = Uri.parse('https://wa.me/$whatsappPhone');

        if (await canLaunchUrl(whatsappUri)) {
          await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
          Get.snackbar(
            'WhatsApp',
            'Opening WhatsApp to contact $cleanPhone',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF25D366).withValues(alpha: 0.8),
            colorText: Colors.white,
            icon: const Icon(FontAwesomeIcons.whatsapp, color: Colors.white),
            duration: const Duration(seconds: 2),
          );
        } else {
          throw 'Could not launch WhatsApp';
        }
      } catch (e) {
        debugPrint('Error launching WhatsApp: $e');
        Get.snackbar(
          'WhatsApp Failed',
          'Could not open WhatsApp. Please ensure WhatsApp is installed.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.error, color: Colors.white),
        );
      }
    } else {
      Get.snackbar(
        'Error',
        'Phone number not available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }

  Future<void> _sendMessage(String? phone) async {
    if (phone?.isNotEmpty == true) {
      try {
        // Clean the phone number (remove any spaces, dashes, etc.)
        String cleanPhone = phone!.replaceAll(RegExp(r'[^\d+]'), '');

        // Add +91 prefix if not present for Indian numbers
        if (!cleanPhone.startsWith('+') && cleanPhone.length == 10) {
          cleanPhone = '+91$cleanPhone';
        }

        final Uri smsUri = Uri(scheme: 'sms', path: cleanPhone);

        if (await canLaunchUrl(smsUri)) {
          await launchUrl(smsUri);
          Get.snackbar(
            'Messaging',
            'Opening messaging app to contact $cleanPhone',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue.withValues(alpha: 0.8),
            colorText: Colors.white,
            icon: const Icon(Icons.message, color: Colors.white),
            duration: const Duration(seconds: 2),
          );
        } else {
          throw 'Could not launch messaging app';
        }
      } catch (e) {
        debugPrint('Error launching messaging app: $e');
        Get.snackbar(
          'Messaging Failed',
          'Could not open messaging app. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.error, color: Colors.white),
        );
      }
    } else {
      Get.snackbar(
        'Error',
        'Phone number not available',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }

  void _sendEmail(String? email) {
    if (email?.isNotEmpty == true) {
      Get.snackbar(
        'Email',
        'Opening email app to contact $email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }
}
