import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'transporter_results_view.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/theme_controller.dart';

class VerifiedTransportersView extends StatelessWidget {
  const VerifiedTransportersView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Verified Transporters',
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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: ThemeService.dividerColor),
                  borderRadius: BorderRadius.circular(50),
                  color: ThemeService.cardColor,
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for transporter by name, city, route...',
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
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildFilterOption(Icons.location_on, 'Location'),
                    _buildFilterOption(Icons.local_shipping, 'Vehicle Type'),
                    _buildFilterOption(Icons.route, 'Routes'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 10,
                  children: [
                    _buildFilterOption(
                      Icons.check_circle,
                      'Verified',
                      isWide: true,
                    ),
                  ],
                ),
              ),
              Divider(
                height: 40,
                color: ThemeService.dividerColor,
              ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Get.to(() => const TransporterResultsView());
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
      ),
    );
  }

  Widget _buildFilterOption(
    IconData icon,
    String label, {
    bool isWide = false,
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
        children: [
          Icon(icon, color: ThemeService.iconColor, size: 20),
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
