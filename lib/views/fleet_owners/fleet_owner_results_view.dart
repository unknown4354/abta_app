import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'fleet_owner_detail_view.dart';

class FleetOwnerResultsView extends StatelessWidget {
  const FleetOwnerResultsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Results for Verified Fleet Owners',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          GestureDetector(
            onTap: () {
              Get.to(
                () => FleetOwnerDetailView(
                  name: 'Ravi Transport Co.',
                  phone: '+91 98765 11111',
                  fleetSize: 25,
                  homeLocation: 'Delhi',
                  languagesSpoken: 'Hindi, English',
                  yearsOfExperience: 12,
                  preferredRoutes: 'Delhi – Mumbai',
                  references: [
                    {'name': 'Sharma Logistics', 'phone': '+91 98770 12345'},
                    {'name': 'Verma Carriers', 'phone': '+91 98761 54321'},
                  ],
                  imageUrl: '',
                ),
              );
            },
            child: _buildFleetOwnerCard('Ravi Transport Co.', 'Delhi', 25, 4.8),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              Get.to(
                () => FleetOwnerDetailView(
                  name: 'Singh Fleet Services',
                  phone: '+91 91234 22222',
                  fleetSize: 40,
                  homeLocation: 'Ludhiana',
                  languagesSpoken: 'Punjabi, Hindi',
                  yearsOfExperience: 15,
                  preferredRoutes: 'Punjab – All India',
                  references: [
                    {'name': 'Bhatia Logistics', 'phone': '+91 98765 33333'},
                    {'name': 'Kumar Transport', 'phone': '+91 98765 44444'},
                  ],
                  imageUrl: '',
                ),
              );
            },
            child: _buildFleetOwnerCard(
              'Singh Fleet Services',
              'Ludhiana',
              40,
              4.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFleetOwnerCard(
    String name,
    String location,
    int fleetSize,
    double rating,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 32, child: Icon(Icons.business, size: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(location, style: TextStyle(color: Colors.grey.shade700)),
                Text('Fleet Size: $fleetSize'),
                Row(
                  children: [
                    Text(
                      rating.toString(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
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
    );
  }
}
