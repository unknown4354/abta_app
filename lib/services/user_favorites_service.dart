import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'firebase_auth_service.dart';

class UserFavoritesService extends GetxController {
  static UserFavoritesService get to => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

  // Observable lists
  final RxList<String> _favoriteUserIds = <String>[].obs;
  final RxMap<String, int> _userLikeCounts = <String, int>{}.obs;
  final RxBool isLoading = false.obs;

  // Getters
  List<String> get favoriteUserIds => _favoriteUserIds;
  Map<String, int> get userLikeCounts => _userLikeCounts;

  @override
  void onInit() {
    super.onInit();
    _loadUserFavorites();
    _listenToLikeCounts();
  }

  String get _currentUserId => _authService.currentUser?.uid ?? '';

  /// Load user's favorite list from Firestore
  Future<void> _loadUserFavorites() async {
    if (_currentUserId.isEmpty) return;

    try {
      isLoading.value = true;
      final doc = await _firestore
          .collection('user_favorites')
          .doc(_currentUserId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final favorites = List<String>.from(data['favorites'] ?? []);
        _favoriteUserIds.assignAll(favorites);
      }
    } catch (e) {
      debugPrint('Error loading user favorites: $e');
      // Don't show user error for favorites loading failure
      // The app will work without favorites functionality
      if (e.toString().contains('permission-denied')) {
        debugPrint('Favorites permission issue - check Firestore rules');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Listen to like counts for all users
  void _listenToLikeCounts() {
    _firestore.collection('user_likes').snapshots().listen(
      (snapshot) {
        try {
          final likeCounts = <String, int>{};
          for (var doc in snapshot.docs) {
            final data = doc.data();
            likeCounts[doc.id] = data['likeCount'] ?? 0;
          }
          _userLikeCounts.assignAll(likeCounts);
        } catch (e) {
          debugPrint('Error processing like counts snapshot: $e');
        }
      },
      onError: (error) {
        debugPrint('Error listening to like counts: $error');
        // Don't show user-facing error for this background operation
        // The app will continue to work without live like count updates
      },
    );
  }

  /// Check if a user is in favorites
  bool isFavorite(String userId) {
    return _favoriteUserIds.contains(userId);
  }

  /// Get like count for a user
  int getLikeCount(String userId) {
    return _userLikeCounts[userId] ?? 0;
  }

  /// Toggle favorite status for a user
  Future<bool> toggleFavorite(String userId, String userName) async {
    if (_currentUserId.isEmpty) {
      Get.snackbar(
        'Authentication Required',
        'Please log in to add favorites',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.warning, color: Colors.white),
      );
      return false;
    }

    try {
      final isFav = isFavorite(userId);

      if (isFav) {
        // Remove from favorites
        _favoriteUserIds.remove(userId);
        await _removeLike(userId);

        Get.snackbar(
          'Removed from Favorites',
          '$userName removed from your favorites',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.grey.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.favorite_border, color: Colors.white),
          duration: const Duration(seconds: 2),
        );
      } else {
        // Add to favorites
        _favoriteUserIds.add(userId);
        await _addLike(userId);

        Get.snackbar(
          'Added to Favorites',
          '$userName added to your favorites',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.pink.withValues(alpha: 0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.favorite, color: Colors.white),
          duration: const Duration(seconds: 2),
        );
      }

      // Update Firestore
      await _updateFavoritesInFirestore();
      return !isFav;
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      Get.snackbar(
        'Error',
        'Failed to update favorites. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
      return false;
    }
  }

  /// Add a like to a user
  Future<void> _addLike(String userId) async {
    try {
      await _firestore.collection('user_likes').doc(userId).set({
        'likeCount': FieldValue.increment(1),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Add to user's liked_by array
      await _firestore.collection('user_likes').doc(userId).update({
        'likedBy': FieldValue.arrayUnion([_currentUserId]),
      });
    } catch (e) {
      debugPrint('Error adding like: $e');
    }
  }

  /// Remove a like from a user
  Future<void> _removeLike(String userId) async {
    try {
      await _firestore.collection('user_likes').doc(userId).update({
        'likeCount': FieldValue.increment(-1),
        'lastUpdated': FieldValue.serverTimestamp(),
        'likedBy': FieldValue.arrayRemove([_currentUserId]),
      });
    } catch (e) {
      debugPrint('Error removing like: $e');
    }
  }

  /// Update user's favorites list in Firestore
  Future<void> _updateFavoritesInFirestore() async {
    try {
      await _firestore.collection('user_favorites').doc(_currentUserId).set({
        'favorites': _favoriteUserIds.toList(),
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating favorites in Firestore: $e');
    }
  }

  /// Get user's favorite profiles
  Future<List<Map<String, dynamic>>> getFavoriteProfiles() async {
    if (_favoriteUserIds.isEmpty) return [];

    try {
      final List<Map<String, dynamic>> favoriteProfiles = [];

      for (String userId in _favoriteUserIds) {
        try {
          final doc = await _firestore.collection('users').doc(userId).get();
          if (doc.exists) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            favoriteProfiles.add(data);
          }
        } catch (e) {
          debugPrint('Error fetching favorite profile $userId: $e');
        }
      }

      return favoriteProfiles;
    } catch (e) {
      debugPrint('Error getting favorite profiles: $e');
      return [];
    }
  }

  /// Clear all favorites (for logout or reset)
  void clearFavorites() {
    _favoriteUserIds.clear();
    _userLikeCounts.clear();
  }

  /// Get most liked users
  Future<List<Map<String, dynamic>>> getMostLikedUsers({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('user_likes')
          .orderBy('likeCount', descending: true)
          .limit(limit)
          .get();

      final List<Map<String, dynamic>> mostLikedUsers = [];

      for (var doc in snapshot.docs) {
        try {
          final userDoc =
              await _firestore.collection('users').doc(doc.id).get();
          if (userDoc.exists) {
            final userData = userDoc.data() as Map<String, dynamic>;
            userData['id'] = userDoc.id;
            userData['likeCount'] = doc.data()['likeCount'] ?? 0;
            mostLikedUsers.add(userData);
          }
        } catch (e) {
          debugPrint('Error fetching user data for ${doc.id}: $e');
        }
      }

      return mostLikedUsers;
    } catch (e) {
      debugPrint('Error getting most liked users: $e');
      return [];
    }
  }
}
