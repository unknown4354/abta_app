import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'broker_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/theme_controller.dart';

class BrokerResultsView extends StatelessWidget {
  const BrokerResultsView({Key? key}) : super(key: key);

  // Extract constants for better performance
  static const double _cardPadding = 16.0;
  static const double _avatarRadius = 40.0;
  static const double _iconSize = 40.0;
  static const double _spacingHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Results for Verified Brokers',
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
        body: Column(
          children: [
            _buildFilterChips(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _BrokerCard(
                    name: 'Singh Transport',
                    phone: '12345 67890',
                    location: 'Ludhiana, Punjab',
                    vehicleTypes: const ['Container', 'Tipper'],
                    route: 'Rahi',
                    rating: 4.5,
                    onTap: () => _navigateToBrokerDetail('Singh Transport'),
                  ),
                  const SizedBox(height: _spacingHeight),
                  _BrokerCard(
                    name: 'Rajesh Logistics',
                    phone: '12345 67890',
                    location: 'Amritsar, Punjab',
                    vehicleTypes: const ['Tipper'],
                    route: 'Dehradun → Jaipur',
                    rating: 4.2,
                    onTap: () => _navigateToBrokerDetail('Rajesh Logistics'),
                  ),
                  const SizedBox(height: _spacingHeight),
                  _BrokerCard(
                    name: 'Bhatia Translines',
                    phone: '12345 67890',
                    location: 'Jalandhar, Punjab',
                    vehicleTypes: const ['FTL', '32 ft SXL'],
                    route: 'ABTA VERIFED',
                    rating: 4.0,
                    isVerified: true,
                    onTap: () => _navigateToBrokerDetail('Bhatia Translines'),
                  ),
                  const SizedBox(height: _spacingHeight),
                  _BrokerCard(
                    name: 'Arora Carriers',
                    phone: '12345 67890',
                    location: 'Patiala, Punjab',
                    vehicleTypes: const [],
                    route: '',
                    rating: 0,
                    hideRating: true,
                    onTap: () => _navigateToBrokerDetail('Arora Carriers'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToBrokerDetail(String name) {
    final Map<String, BrokerDetailView Function()> brokerDetails = {
      'Singh Transport': () => BrokerDetailView(
            name: 'Singh Transport',
            phone: '+91 98765 43210',
            licenseNumber: 'DL14 20220003801',
            homeLocation: 'New Delhi',
            languagesSpoken: 'Hindi',
            yearsOfExperience: 8,
            preferredTruckType: '32 ft SXL',
            preferredRoutes: 'Delhi – Mumbai',
            references: const [
              {'name': 'Rakesh Transport', 'phone': '+91 98770 12345'},
              {'name': 'Mahesh Logistics', 'phone': '+91 98761 54321'},
            ],
            imageUrl: '',
          ),
      'Rajesh Logistics': () => BrokerDetailView(
            name: 'Rajesh Logistics',
            phone: '+91 91234 56789',
            licenseNumber: 'PB10 20210001234',
            homeLocation: 'Amritsar',
            languagesSpoken: 'Punjabi, Hindi',
            yearsOfExperience: 5,
            preferredTruckType: 'Tipper',
            preferredRoutes: 'Dehradun → Jaipur',
            references: const [
              {'name': 'Sharma Transport', 'phone': '+91 98765 11111'},
              {'name': 'Kumar Logistics', 'phone': '+91 98765 22222'},
            ],
            imageUrl: '',
          ),
      'Bhatia Translines': () => BrokerDetailView(
            name: 'Bhatia Translines',
            phone: '+91 99887 66554',
            licenseNumber: 'PB08 20190004567',
            homeLocation: 'Jalandhar',
            languagesSpoken: 'Hindi, English',
            yearsOfExperience: 10,
            preferredTruckType: '32 ft SXL',
            preferredRoutes: 'Punjab – All India',
            references: const [
              {'name': 'Verma Transport', 'phone': '+91 98765 33333'},
              {'name': 'Singh Logistics', 'phone': '+91 98765 44444'},
            ],
            imageUrl: '',
          ),
      'Arora Carriers': () => BrokerDetailView(
            name: 'Arora Carriers',
            phone: '+91 98760 12345',
            licenseNumber: 'PB11 20230007890',
            homeLocation: 'Patiala',
            languagesSpoken: 'Hindi, Punjabi',
            yearsOfExperience: 6,
            preferredTruckType: 'Container',
            preferredRoutes: 'Patiala – Delhi',
            references: const [
              {'name': 'Gupta Transport', 'phone': '+91 98765 55555'},
              {'name': 'Malik Logistics', 'phone': '+91 98765 66666'},
            ],
            imageUrl: '',
          ),
    };

    if (brokerDetails.containsKey(name)) {
      Get.to(() => brokerDetails[name]!());
    }
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildChip('Punjab'),
          const SizedBox(width: 8),
          _buildChip('32 ft SXL'),
          const SizedBox(width: 8),
          _buildChip('4.0+ rating'),
          const SizedBox(width: 8),
          _buildChip('ABTA Verified'),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    return Chip(
      backgroundColor: ThemeService.isDarkMode
          ? ThemeService.primaryColor.withValues(alpha: 0.3)
          : Colors.blue.shade50,
      label: Text(
        label,
        style: TextStyle(
          color: ThemeService.textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _BrokerCard extends StatelessWidget {
  final String name;
  final String phone;
  final String location;
  final List<String> vehicleTypes;
  final String route;
  final double rating;
  final bool isVerified;
  final bool hideRating;
  final VoidCallback onTap;

  const _BrokerCard({
    Key? key,
    required this.name,
    required this.phone,
    required this.location,
    required this.vehicleTypes,
    required this.route,
    required this.rating,
    this.isVerified = false,
    this.hideRating = false,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(BrokerResultsView._cardPadding),
        decoration: BoxDecoration(
          border: Border.all(color: ThemeService.dividerColor),
          borderRadius: BorderRadius.circular(12),
          color: ThemeService.cardColor,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile image
            CircleAvatar(
              radius: BrokerResultsView._avatarRadius,
              backgroundColor: ThemeService.isDarkMode
                  ? Colors.grey.shade800
                  : Colors.grey.shade200,
              child: Icon(Icons.person,
                  size: BrokerResultsView._iconSize,
                  color: ThemeService.isDarkMode
                      ? Colors.grey.shade300
                      : Colors.grey.shade700),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: ThemeService.textColor,
                          ),
                        ),
                      ),
                      if (isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: ThemeService.primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Verified',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    location,
                    style: TextStyle(
                      color: ThemeService.isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (vehicleTypes.isNotEmpty)
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: vehicleTypes
                          .map(
                            (type) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: ThemeService.isDarkMode
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                type,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ThemeService.textColor,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  if (route.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      route,
                      style: TextStyle(
                        color: ThemeService.textColor,
                      ),
                    ),
                  ],
                  if (!hideRating) ...[
                    const SizedBox(height: 8),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
