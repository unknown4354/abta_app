import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'fleet_owner_results_view.dart';
import '../../controllers/theme_service.dart';

class VerifiedFleetOwnersView extends StatelessWidget {
  const VerifiedFleetOwnersView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          appBar: AppBar(
            title: Text(
              'Verified Fleet Owners',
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
              children: [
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
                const SizedBox(height: 20),

                // Filter options in Column instead of Row
                // First row
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildFilterOption(Icons.location_on, 'Location'),
                      _buildFilterOption(
                        FontAwesomeIcons.truck,
                        'Fleet Size',
                        iconSize: 16,
                      ),
                      _buildFilterOption(Icons.route, 'Routes'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Second row
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildFilterOption(Icons.star, 'Rating'),
                      _buildFilterOption(Icons.language, 'Language'),
                      _buildFilterOption(Icons.access_time, 'Experience'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ABTA Verified filter
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 10,
                    children: [
                      _buildFilterOption(
                        Icons.check_circle,
                        'ABTA Verified',
                        isWide: true,
                      ),
                    ],
                  ),
                ),

                Divider(
                  height: 40,
                  color: ThemeService.dividerColor,
                ),

                // Show Results button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.to(() => const FleetOwnerResultsView());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeService.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Show Results',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildFilterOption(
    IconData icon,
    String label, {
    bool isWide = false,
    MainAxisAlignment alignment = MainAxisAlignment.start,
    double iconSize = 20,
  }) {
    return Container(
      width: isWide ? 170 : null,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: ThemeService.dividerColor),
        borderRadius: BorderRadius.circular(50),
        color: ThemeService.cardColor,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment,
        children: [
          Icon(icon, color: ThemeService.iconColor, size: iconSize),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: ThemeService.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
