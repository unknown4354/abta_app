import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_service.dart';
import '../../utils/navigation_utils.dart';

class VerifiedFleetOwnerView extends StatelessWidget {
  const VerifiedFleetOwnerView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      appBar: AppBar(
        backgroundColor: ThemeService.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeService.textColor),
          onPressed: () => NavigationUtils.pop(context),
        ),
        title: Text(
          'FLEET OWNER DASHBOARD',
          style: TextStyle(
            color: ThemeService.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.business,
                  size: 80,
                  color: const Color(0xFF2563EB),
                ),
                const SizedBox(height: 24),
                Text(
                  'Fleet Owner Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your fleet owner dashboard will be available here.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                  ),
                  onPressed: () {
                    Get.snackbar(
                      'Coming Soon',
                      'Fleet owner features are under development',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: const Color(0xFF2563EB).withOpacity(0.1),
                      colorText: const Color(0xFF1E40AF),
                    );
                  },
                  child: Text('explore_features'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
