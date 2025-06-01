import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'transporter_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/theme_controller.dart';

class TransporterResultsView extends StatelessWidget {
  const TransporterResultsView({Key? key}) : super(key: key);

  static const double _cardPadding = 16.0;
  static const double _avatarRadius = 32.0;
  static const double _iconSize = 32.0;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Results for Verified Transporters',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ThemeService.textColor,
            ),
          ),
          backgroundColor: ThemeService.backgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: ThemeService.iconColor),
            onPressed: () => Get.back(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _TransporterCard(
              name: 'Global Transporters',
              location: 'Mumbai',
              vehicleType: '32 ft SXL',
              rating: 4.9,
              onTap: () => _navigateToTransporterDetail('Global Transporters'),
            ),
            const SizedBox(height: 20),
            _TransporterCard(
              name: 'Express Movers',
              location: 'Chennai',
              vehicleType: 'Container',
              rating: 4.6,
              onTap: () => _navigateToTransporterDetail('Express Movers'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToTransporterDetail(String name) {
    final Map<String, TransporterDetailView Function()> transporterDetails = {
      'Global Transporters': () => TransporterDetailView(
        name: 'Global Transporters',
        phone: '+91 98765 99999',
        vehicleType: '32 ft SXL',
        homeLocation: 'Mumbai',
        languagesSpoken: 'Hindi, English',
        yearsOfExperience: 15,
        preferredRoutes: 'Mumbai – Delhi',
        references: [
          {'name': 'Ravi Logistics', 'phone': '+91 98770 12345'},
          {'name': 'Sharma Carriers', 'phone': '+91 98761 54321'},
        ],
        imageUrl: '',
      ),
      'Express Movers': () => TransporterDetailView(
        name: 'Express Movers',
        phone: '+91 91234 88888',
        vehicleType: 'Container',
        homeLocation: 'Chennai',
        languagesSpoken: 'Tamil, Hindi',
        yearsOfExperience: 10,
        preferredRoutes: 'Chennai – Bangalore',
        references: [
          {'name': 'Kumar Logistics', 'phone': '+91 98765 33333'},
          {'name': 'Verma Transport', 'phone': '+91 98765 44444'},
        ],
        imageUrl: '',
      ),
    };

    if (transporterDetails.containsKey(name)) {
      Get.to(() => transporterDetails[name]!());
    }
  }
}

class _TransporterCard extends StatelessWidget {
  final String name;
  final String location;
  final String vehicleType;
  final double rating;
  final VoidCallback onTap;

  const _TransporterCard({
    Key? key,
    required this.name,
    required this.location,
    required this.vehicleType,
    required this.rating,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(TransporterResultsView._cardPadding),
        decoration: BoxDecoration(
          border: Border.all(color: ThemeService.dividerColor),
          borderRadius: BorderRadius.circular(12),
          color: ThemeService.cardColor,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: TransporterResultsView._avatarRadius,
              backgroundColor: ThemeService.isDarkMode
                  ? Colors.grey.shade800
                  : Colors.grey.shade300,
              child: Icon(
                Icons.local_shipping,
                size: TransporterResultsView._iconSize,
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
                    'Vehicle: $vehicleType',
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
