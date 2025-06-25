import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../common/user_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../services/user_favorites_service.dart';
import 'package:share_plus/share_plus.dart';
import '../../widgets/user_database_tile.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favoritesService = Get.find<UserFavoritesService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: ThemeService.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeService.textColor),
          onPressed: () => Get.back(),
        ),
      ),
      backgroundColor: ThemeService.backgroundColor,
      body: Obx(() {
        if (favoritesService.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (favoritesService.favoriteUserIds.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No Favorites Yet',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start liking profiles to see them here',
                  style: TextStyle(
                    fontSize: 16,
                    color: ThemeService.onSurfaceVariantColor,
                  ),
                ),
              ],
            ),
          );
        }

        return FutureBuilder<List<Map<String, dynamic>>>(
          future: favoritesService.getFavoriteProfiles(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error Loading Favorites',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ThemeService.textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      style: TextStyle(
                        color: ThemeService.onSurfaceVariantColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            final favorites = snapshot.data ?? [];

            if (favorites.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Favorites Found',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: ThemeService.textColor,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final userData = favorites[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: UserDatabaseTile(
                    userData: userData,
                    onTap: () {
                      Get.to(() => UserDetailView(userData: userData));
                    },
                  ),
                );
              },
            );
          },
        );
      }),
      floatingActionButton: Obx(() {
        if (favoritesService.favoriteUserIds.isNotEmpty) {
          return FloatingActionButton.extended(
            onPressed: () async {
              final favorites = await favoritesService.getFavoriteProfiles();
              if (favorites.isNotEmpty) {
                await _shareMultipleFavorites(favorites);
              }
            },
            icon: const Icon(Icons.share),
            label: Text('share_all'.tr),
            backgroundColor: Colors.blue,
          );
        }
        return const SizedBox.shrink();
      }),
    );
  }

  Future<void> _shareMultipleFavorites(
      List<Map<String, dynamic>> favorites) async {
    try {
      final StringBuffer text = StringBuffer();

      text.writeln('Check out my favorite professionals on ABTA!');
      text.writeln();
      text.writeln('🚛 *ABTA Professional Profiles*');
      text.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
      text.writeln();

      for (int i = 0; i < favorites.length; i++) {
        final userData = favorites[i];
        final name = userData['fullName'] ?? userData['name'] ?? 'Professional';
        final phone = userData['phoneNumber'] ?? userData['phone'];
        final location = userData['location'] ?? userData['homeLocation'];

        text.writeln('${i + 1}. 👤 *$name*');
        if (phone?.isNotEmpty == true) {
          text.writeln('   📞 $phone');
        }
        if (location?.isNotEmpty == true) {
          text.writeln('   📍 $location');
        }
        text.writeln();
      }

      text.writeln('🔗 *Shared via ABTA App*');
      text.writeln('All Bharatiya Transport Association');

      await Share.share(
        text.toString(),
        subject: 'ABTA Professional Profiles',
      );

      Get.snackbar(
        'Profiles Shared',
        '${favorites.length} profiles shared successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
        icon: const Icon(Icons.share, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Error sharing profiles: $e');
      Get.snackbar(
        'Share Failed',
        'Failed to share profiles. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }
}
