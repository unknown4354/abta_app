import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user_type.dart';
import '../controllers/theme_service.dart';

class UserDatabaseTile extends StatelessWidget {
  final Map<String, dynamic> userData;
  final VoidCallback? onTap;

  const UserDatabaseTile({
    Key? key,
    required this.userData,
    this.onTap,
  }) : super(key: key);

  // Fetch actual rating from Firebase database
  Future<double> _getActualRating() async {
    try {
      final userId = userData['id'] ?? userData['userId'] ?? userData['uid'];
      if (userId == null) return 0.0;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final docData = userDoc.data() as Map<String, dynamic>;
        final actualRating = docData['rating'];

        if (actualRating != null) {
          if (actualRating is num) {
            return actualRating.toDouble();
          } else if (actualRating is String) {
            return double.tryParse(actualRating) ?? 0.0;
          }
        }
      }
    } catch (e) {
      // Silent fallback on error
    }

    // Fallback to cached rating
    if (userData['rating'] is num) {
      return (userData['rating'] as num).toDouble();
    } else if (userData['rating'] is String) {
      return double.tryParse(userData['rating']) ?? 0.0;
    }
    return 0.0;
  }

  // Build profile image with fallback to default avatar
  Widget _buildProfileImage() {
    final profileImageUrl = userData['profileImageUrl'] ??
        userData['profileImage'] ??
        userData['avatar'] ??
        userData['photo'] ??
        userData['photoURL'] ??
        userData['imageUrl'] ??
        userData['picture'] ??
        userData['profilePhoto'] ??
        userData['profilePhotoUrl'];

    if (profileImageUrl != null && profileImageUrl.toString().isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: profileImageUrl.toString(),
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: _getUserTypeColor(userData['userTypeDisplay'] ?? '')
              .withOpacity(0.2),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getUserTypeColor(userData['userTypeDisplay'] ?? ''),
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) => _buildDefaultAvatar(),
        memCacheHeight: 200,
        memCacheWidth: 200,
        maxHeightDiskCache: 400,
        maxWidthDiskCache: 400,
      );
    } else {
      return _buildDefaultAvatar();
    }
  }

  // Build default avatar with user initials
  Widget _buildDefaultAvatar() {
    final name = userData['name'] ?? userData['fullName'] ?? 'Unknown User';
    final initials = _getInitials(name);
    final userTypeColor = _getUserTypeColor(userData['userTypeDisplay'] ?? '');

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            userTypeColor.withOpacity(0.8),
            userTypeColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  // Get user initials from name
  String _getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  // Check if user is online
  bool _isUserOnline() {
    final lastActive = userData['lastActiveAt'] ?? userData['lastSeen'];
    if (lastActive != null) {
      try {
        DateTime lastActiveDate;
        if (lastActive is DateTime) {
          lastActiveDate = lastActive;
        } else {
          lastActiveDate = DateTime.parse(lastActive.toString());
        }

        final now = DateTime.now();
        final difference = now.difference(lastActiveDate);
        return difference.inMinutes < 10;
      } catch (e) {
        return false;
      }
    }
    return userData['name']?.hashCode.isEven ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final userTypeColor = _getUserTypeColor(userData['userTypeDisplay'] ?? '');
    final userName = userData['name'] ?? 'Unknown User';
    final userType = userData['userTypeDisplay'] ?? 'Unknown Type';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF404040) : Colors.grey[200]!,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Profile Avatar
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: userTypeColor.withOpacity(0.1),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: _buildProfileImage(),
                      ),
                    ),
                    // Online Status Indicator
                    if (_isUserOnline())
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 16),

                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and verification
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              userName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1F2937),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (userData['verified'] == true)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.verified,
                                color: Colors.blue,
                                size: 16,
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      // User type and experience
                      Row(
                        children: [
                          Text(
                            userType,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: userTypeColor,
                            ),
                          ),
                          if (userData['experience'] != null &&
                              userData['experience'] != '0')
                            Text(
                              ' • ${userData['experience']} years',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? const Color(0xFF9CA3AF)
                                    : const Color(0xFF6B7280),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Key information
                      _buildKeyInfo(isDark),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // Rating and action column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Rating
                    FutureBuilder<double>(
                      future: _getActualRating(),
                      builder: (context, snapshot) {
                        final rating = snapshot.data ?? 0.0;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFFFFF8E1).withOpacity(0.1)
                                : Colors.amber[50],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                color: isDark
                                    ? const Color(0xFFFFB300)
                                    : Colors.amber[600],
                                size: 12,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating > 0 ? rating.toStringAsFixed(1) : 'New',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? const Color(0xFFFFB300)
                                      : Colors.amber[700],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 8),

                    // View Details Button
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: userTypeColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Build key information row
  Widget _buildKeyInfo(bool isDark) {
    final userType = userData['userTypeDisplay'] ?? '';
    final info = <String>[];

    switch (userType.toLowerCase()) {
      case 'driver':
        if (userData['truckTypePreference'] != null) {
          final truckTypes = userData['truckTypePreference'];
          if (truckTypes is List && truckTypes.isNotEmpty) {
            info.add(truckTypes.first.toString());
          }
        }
        if (userData['location'] != null &&
            userData['location'].toString().isNotEmpty) {
          info.add(userData['location'].toString());
        }
        break;

      case 'fleet owner':
        if (userData['fleetSize'] != null && userData['fleetSize'] != '0') {
          info.add('${userData['fleetSize']} vehicles');
        }
        if (userData['location'] != null &&
            userData['location'].toString().isNotEmpty) {
          info.add(userData['location'].toString());
        }
        break;

      case 'broker':
        if (userData['specialization'] != null &&
            userData['specialization'] != 'Not specified') {
          info.add(userData['specialization'].toString());
        }
        if (userData['location'] != null &&
            userData['location'].toString().isNotEmpty) {
          info.add(userData['location'].toString());
        }
        break;

      case 'transporter':
        if (userData['companyName'] != null &&
            userData['companyName'] != 'Not specified') {
          info.add(userData['companyName'].toString());
        }
        if (userData['location'] != null &&
            userData['location'].toString().isNotEmpty) {
          info.add(userData['location'].toString());
        }
        break;
    }

    if (info.isEmpty) return const SizedBox.shrink();

    return Text(
      info.take(2).join(' • '),
      style: TextStyle(
        fontSize: 12,
        color: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
        fontWeight: FontWeight.w400,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Color _getUserTypeColor(String userTypeDisplay) {
    switch (userTypeDisplay.toLowerCase()) {
      case 'driver':
      case 'truck owner':
        return const Color(0xFFEA580C);
      case 'fleet owner':
      case 'fleet':
        return const Color(0xFF2563EB);
      case 'broker':
      case 'brokers':
        return const Color(0xFF0D9488);
      case 'transporter':
      case 'transport':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _formatDate(dynamic date) {
    try {
      if (date == null) return '';

      DateTime dateTime;
      if (date is DateTime) {
        dateTime = date;
      } else if (date is String) {
        dateTime = DateTime.parse(date);
      } else {
        return '';
      }

      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays < 1) {
        return 'Today';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        return '${(difference.inDays / 7).floor()} weeks ago';
      } else if (difference.inDays < 365) {
        return '${(difference.inDays / 30).floor()} months ago';
      } else {
        return '${(difference.inDays / 365).floor()} years ago';
      }
    } catch (e) {
      return '';
    }
  }
}
