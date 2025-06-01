import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'driver_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/theme_controller.dart';

class DriverResultsView extends StatelessWidget {
  const DriverResultsView({Key? key}) : super(key: key);

  // Extract constants to avoid recreating them
  static const double _cardPadding = 16.0;
  static const double _avatarRadius = 32.0;
  static const double _iconSize = 32.0;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Results for Verified Drivers',
            style: TextStyle(
              fontSize: 24,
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
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _DriverCard(
              name: 'Amit Sharma',
              location: 'New Delhi',
              experience: 8,
              truckType: '32 ft SXL',
              rating: 4.7,
              onTap: () => _navigateToDriverDetail('Amit Sharma'),
            ),
            const SizedBox(height: 20),
            _DriverCard(
              name: 'Suresh Kumar',
              location: 'Amritsar',
              experience: 5,
              truckType: 'Tipper',
              rating: 4.2,
              onTap: () => _navigateToDriverDetail('Suresh Kumar'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDriverDetail(String name) {
    final Map<String, DriverDetailView Function()> driverDetails = {
      'Amit Sharma': () => DriverDetailView(
            name: 'Amit Sharma',
            phone: '+91 98765 43210',
            licenseNumber: 'DL14 20220003801',
            homeLocation: 'New Delhi',
            languagesSpoken: 'Hindi',
            yearsOfExperience: 8,
            preferredTruckType: '32 ft SXL',
            preferredRoutes: 'Delhi – Mumbai',
            references: [
              {'name': 'Rakesh Transport', 'phone': '+91 98770 12345'},
              {'name': 'Mahesh Logistics', 'phone': '+91 98761 54321'},
            ],
            imageUrl: '',
          ),
      'Suresh Kumar': () => DriverDetailView(
            name: 'Suresh Kumar',
            phone: '+91 91234 56789',
            licenseNumber: 'PB10 20210001234',
            homeLocation: 'Amritsar',
            languagesSpoken: 'Punjabi, Hindi',
            yearsOfExperience: 5,
            preferredTruckType: 'Tipper',
            preferredRoutes: 'Amritsar – Jaipur',
            references: [
              {'name': 'Sharma Transport', 'phone': '+91 98765 11111'},
              {'name': 'Kumar Logistics', 'phone': '+91 98765 22222'},
            ],
            imageUrl: '',
          ),
    };

    if (driverDetails.containsKey(name)) {
      Get.to(() => driverDetails[name]!());
    }
  }
}

class _DriverCard extends StatelessWidget {
  final String name;
  final String location;
  final int experience;
  final String truckType;
  final double rating;
  final VoidCallback onTap;

  const _DriverCard({
    Key? key,
    required this.name,
    required this.location,
    required this.experience,
    required this.truckType,
    required this.rating,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(DriverResultsView._cardPadding),
        decoration: BoxDecoration(
          border: Border.all(color: ThemeService.dividerColor),
          borderRadius: BorderRadius.circular(12),
          color: ThemeService.cardColor,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: DriverResultsView._avatarRadius,
              backgroundColor: ThemeService.isDarkMode
                  ? Colors.grey.shade800
                  : Colors.grey.shade300,
              child: Icon(
                Icons.person,
                size: DriverResultsView._iconSize,
                color: ThemeService.isDarkMode
                    ? Colors.grey.shade300
                    : Colors.grey.shade700,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: ThemeService.textColor,
                    ),
                  ),
                  Text(
                    location,
                    style: TextStyle(
                      color: ThemeService.isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade700,
                    ),
                  ),
                  Text(
                    'Experience: $experience yrs',
                    style: TextStyle(color: ThemeService.textColor),
                  ),
                  Text(
                    'Truck: $truckType',
                    style: TextStyle(color: ThemeService.textColor),
                  ),
                  Row(
                    children: [
                      Text(
                        rating.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ThemeService.textColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
