import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../controllers/theme_service.dart';
import '../../services/navigation_service.dart';

class BrokerDetailsView extends StatelessWidget {
  const BrokerDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the broker data passed from the search results
    final Map<String, dynamic> brokerData = Get.arguments ?? {};

    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      appBar: AppBar(
        title: Text(
          brokerData['name'] ?? 'Broker Details',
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
            onPressed: () => _shareBrokerDetails(brokerData),
          ),
          IconButton(
            icon: Icon(Icons.favorite_border, color: ThemeService.textColor),
            onPressed: () => _addToFavorites(brokerData),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Broker Profile Header
            _buildProfileHeader(brokerData),
            const SizedBox(height: 24),

            // Key Information Cards
            _buildKeyInfoSection(brokerData),
            const SizedBox(height: 24),

            // Contact Information
            _buildContactSection(brokerData),
            const SizedBox(height: 24),

            // Services & Specialization
            _buildServicesSection(brokerData),
            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(brokerData),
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
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Icon(
                    Icons.badge,
                    size: 40,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'] ?? 'Unknown Broker',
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

            // Rating and Experience Row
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
                if (data['experience'] != null) ...[
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.work,
                      iconColor: Colors.blue,
                      title: 'Experience',
                      value: '${data['experience']} years',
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
              'Broker Information',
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
              icon: Icons.badge,
              label: 'License Number',
              value: data['license'] ?? 'Not provided',
            ),
            _buildInfoRow(
              icon: Icons.category,
              label: 'Specialization',
              value: data['specialization'] ?? 'General Services',
            ),
            _buildInfoRow(
              icon: Icons.timeline,
              label: 'Years of Operation',
              value: data['yearsOfOperation'] ?? 'Not specified',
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
              icon: Icons.language,
              label: 'Website',
              value: data['website'] ?? 'Not provided',
              onTap: () => _openWebsite(data['website']),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(Map<String, dynamic> data) {
    final services = data['services'] as List<dynamic>? ?? [];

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
              'Services Offered',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
            ),
            const SizedBox(height: 16),
            if (services.isEmpty)
              Text(
                'No services specified',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: services.map((service) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      service.toString(),
                      style: TextStyle(
                        color: Colors.teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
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
                onPressed: () => _contactBroker(data),
                icon: const Icon(Icons.call),
                label: const Text('Contact Broker'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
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
                onPressed: () => _requestQuote(data),
                icon: const Icon(Icons.request_quote),
                label: const Text('Request Quote'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.teal,
                  side: const BorderSide(color: Colors.teal),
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
            onPressed: () => _reportBroker(data),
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
  void _shareBrokerDetails(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Sharing broker details: ${data['name']}',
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

  void _openWebsite(String? website) {
    if (website != null && website != 'Not provided') {
      NavigationService.to.showSnackBar(
        message: 'Opening website: $website',
        type: SnackBarType.info,
      );
    }
  }

  void _contactBroker(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Contacting ${data['name']}...',
      type: SnackBarType.info,
    );
  }

  void _requestQuote(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Quote request sent to ${data['name']}',
      type: SnackBarType.success,
    );
  }

  void _reportBroker(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Report submitted for ${data['name']}',
      type: SnackBarType.warning,
    );
  }
}
