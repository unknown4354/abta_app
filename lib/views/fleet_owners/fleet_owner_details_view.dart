import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../controllers/theme_service.dart';
import '../../services/navigation_service.dart';

class FleetOwnerDetailsView extends StatelessWidget {
  const FleetOwnerDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the fleet owner data passed from the search results
    final Map<String, dynamic> fleetOwnerData = Get.arguments ?? {};

    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      appBar: AppBar(
        title: Text(
          fleetOwnerData['name'] ?? 'Fleet Owner Details',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: ThemeService.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeService.textColor),
          onPressed: () => NavigationService.to.goBack(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share, color: ThemeService.textColor),
            onPressed: () => _shareFleetOwnerDetails(fleetOwnerData),
          ),
          IconButton(
            icon: Icon(Icons.favorite_border, color: ThemeService.textColor),
            onPressed: () => _addToFavorites(fleetOwnerData),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fleet Owner Profile Header
            _buildProfileHeader(fleetOwnerData),
            const SizedBox(height: 24),

            // Key Information Cards
            _buildKeyInfoSection(fleetOwnerData),
            const SizedBox(height: 24),

            // Contact Information
            _buildContactSection(fleetOwnerData),
            const SizedBox(height: 24),

            // Fleet Information
            _buildFleetInfoSection(fleetOwnerData),
            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(fleetOwnerData),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> data) {
    return Card(
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ThemeService.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Picture and Basic Info
            Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(
                    Icons.business,
                    size: 40,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'] ?? 'Unknown Fleet Owner',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.grey[600],
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              data['location'] ?? 'Location not specified',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (data['verified'] == true)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified,
                                color: Colors.green,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'ABTA Verified',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Rating and Fleet Size Row
            Row(
              children: [
                if (data['rating'] != null) ...[
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.star,
                      iconColor: Colors.amber,
                      title: 'Rating',
                      value: data['rating'].toString(),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (data['fleetSize'] != null) ...[
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.directions_car,
                      iconColor: Colors.blue,
                      title: 'Fleet Size',
                      value: '${data['fleetSize']} vehicles',
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ThemeService.textColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyInfoSection(Map<String, dynamic> data) {
    return Card(
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ThemeService.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fleet Owner Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.business,
              label: 'Company',
              value: data['company'] ?? 'Not specified',
            ),
            _buildInfoRow(
              icon: Icons.business_center,
              label: 'Business Type',
              value: data['businessType'] ?? 'Not specified',
            ),
            _buildInfoRow(
              icon: Icons.confirmation_number,
              label: 'Registration Number',
              value: data['registrationNumber'] ?? 'Not provided',
            ),
            _buildInfoRow(
              icon: Icons.timeline,
              label: 'Years in Business',
              value: data['yearsInBusiness'] ?? 'Not specified',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection(Map<String, dynamic> data) {
    return Card(
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ThemeService.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contact Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 16),
            _buildContactRow(
              icon: Icons.phone,
              label: 'Phone',
              value: data['phone'] ?? 'Not provided',
              onTap: () => _makePhoneCall(data['phone']),
            ),
            _buildContactRow(
              icon: Icons.email,
              label: 'Email',
              value: data['email'] ?? 'Not provided',
              onTap: () => _sendEmail(data['email']),
            ),
            _buildContactRow(
              icon: Icons.location_on,
              label: 'Office Address',
              value: data['address'] ?? 'Not provided',
              onTap: () => _openMaps(data['address']),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFleetInfoSection(Map<String, dynamic> data) {
    final vehicleTypes = data['vehicleTypes'] as List<dynamic>? ?? [];
    final operatingRoutes = data['operatingRoutes'] as List<dynamic>? ?? [];

    return Card(
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ThemeService.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fleet Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 16),

            // Fleet statistics
            Row(
              children: [
                if (data['totalVehicles'] != null) ...[
                  Expanded(
                    child: _buildFleetStatCard(
                      'Total Vehicles',
                      data['totalVehicles'].toString(),
                      Icons.directions_car,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (data['availableVehicles'] != null) ...[
                  Expanded(
                    child: _buildFleetStatCard(
                      'Available',
                      data['availableVehicles'].toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 20),

            // Vehicle Types
            Text(
              'Vehicle Types in Fleet',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 8),
            if (vehicleTypes.isEmpty)
              Text(
                'No vehicle types specified',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: vehicleTypes.map((type) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      type.toString(),
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 16),

            // Operating Routes
            Text(
              'Operating Routes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 8),
            if (operatingRoutes.isEmpty)
              Text(
                'No operating routes specified',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: operatingRoutes.map((route) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Icon(Icons.route, color: Colors.grey[600], size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            route.toString(),
                            style: TextStyle(
                              color: ThemeService.textColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFleetStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: ThemeService.textColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.grey[600],
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: ThemeService.textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(
                icon,
                color: Colors.grey[600],
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        color: onTap != null
                            ? Colors.blue
                            : ThemeService.textColor,
                        fontWeight: FontWeight.w500,
                        decoration:
                            onTap != null ? TextDecoration.underline : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _contactFleetOwner(data),
                icon: const Icon(Icons.call),
                label: const Text('Contact'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _requestVehicle(data),
                icon: const Icon(Icons.directions_car),
                label: const Text('Request Vehicle'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue,
                  side: const BorderSide(color: Colors.blue),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _reportFleetOwner(data),
            icon: const Icon(Icons.report),
            label: const Text('Report Issue'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Action methods
  void _shareFleetOwnerDetails(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Sharing fleet owner details: ${data['name']}',
      type: SnackBarType.info,
    );
  }

  void _addToFavorites(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: '${data['name']} added to favorites!',
      type: SnackBarType.success,
    );
  }

  void _makePhoneCall(String? phone) {
    if (phone != null && phone != 'Not provided') {
      NavigationService.to.showSnackBar(
        message: 'Calling $phone...',
        type: SnackBarType.info,
      );
    }
  }

  void _sendEmail(String? email) {
    if (email != null && email != 'Not provided') {
      NavigationService.to.showSnackBar(
        message: 'Opening email to $email...',
        type: SnackBarType.info,
      );
    }
  }

  void _openMaps(String? address) {
    if (address != null && address != 'Not provided') {
      NavigationService.to.showSnackBar(
        message: 'Opening maps for: $address',
        type: SnackBarType.info,
      );
    }
  }

  void _contactFleetOwner(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Contacting ${data['name']}...',
      type: SnackBarType.info,
    );
  }

  void _requestVehicle(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Vehicle request sent to ${data['name']}',
      type: SnackBarType.success,
    );
  }

  void _reportFleetOwner(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Report submitted for ${data['name']}',
      type: SnackBarType.warning,
    );
  }
}
