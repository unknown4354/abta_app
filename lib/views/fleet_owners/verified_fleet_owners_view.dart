import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'fleet_owner_results_view.dart';
import '../../controllers/theme_service.dart';

class VerifiedFleetOwnersView extends StatelessWidget {
  const VerifiedFleetOwnersView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          appBar: AppBar(
            title: Text(
              'Fleet Owners',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
            ),
            backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: ThemeService.iconColor),
              onPressed: () => Get.back(),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        ThemeService.primaryColor.withValues(alpha: 0.1),
                        ThemeService.primaryColor.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ThemeService.primaryColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.business,
                        size: 48,
                        color: ThemeService.primaryColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Find Verified Fleet Owners',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Browse through our verified fleet owners and find the perfect match for your transportation needs.',
                        style: TextStyle(
                          fontSize: 16,
                          color: ThemeService.textColor.withValues(alpha: 0.7),
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: ThemeService.dividerColor),
                    borderRadius: BorderRadius.circular(50),
                    color: ThemeService.cardColor,
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText:
                          'Search for fleet owner by name, city, route...',
                      prefixIcon: Icon(Icons.search,
                          color: ThemeService.isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      hintStyle: TextStyle(
                          color: ThemeService.isDarkMode
                              ? Colors.grey[400]
                              : Colors.grey[600]),
                    ),
                    style: TextStyle(color: ThemeService.textColor),
                  ),
                ),

                const SizedBox(height: 24),

                // Info Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ThemeService.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ThemeService.dividerColor),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: ThemeService.primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'You can search and filter results on the next page with advanced options like location, fleet size, rating, and more.',
                          style: TextStyle(
                            color:
                                ThemeService.textColor.withValues(alpha: 0.8),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Show Fleet Owners button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.to(() => const FleetOwnerResultsView());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeService.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 2,
                    ),
                    icon: const Icon(
                      Icons.business,
                      color: Colors.white,
                      size: 24,
                    ),
                    label: const Text(
                      'Show Fleet Owners',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ));
  }
}
