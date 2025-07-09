import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../controllers/theme_service.dart';
import '../../services/navigation_service.dart';
import '../../services/review_service.dart';
import '../../widgets/review_widgets.dart';
import '../../utils/security_utils.dart';

class BrokerDetailsView extends StatelessWidget {
  const BrokerDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the broker data passed from the search results
    final Map<String, dynamic> brokerData = Get.arguments ?? {};

    // Initialize ReviewService
    Get.put(ReviewService());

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
            const SizedBox(height: 24),

            // Add Reviews Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ReviewsSection(
                userId: brokerData['id'] ??
                    brokerData['userId'] ??
                    brokerData['uid'] ??
                    'demo_broker_${brokerData['name']?.hashCode ?? DateTime.now().millisecondsSinceEpoch}',
                userType: 'broker',
                userName: brokerData['name'] ?? 'Unknown Broker',
              ),
            ),
            const SizedBox(height: 24),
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
                    child: FutureBuilder<double>(
                      future: _getActualRating(data),
                      builder: (context, snapshot) {
                        final rating = snapshot.data ??
                            (data['rating'] is num
                                ? (data['rating'] as num).toDouble()
                                : double.tryParse(data['rating'].toString()) ??
                                    0.0);
                        return _buildStatCard(
                          icon: Icons.star,
                          iconColor: Colors.amber,
                          title: 'Rating',
                          value: rating.toStringAsFixed(1),
                        );
                      },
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
    return Column(
      children: [
        // Basic Business Information Card
        Card(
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
                  'Business Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                if (data['gstNumber'] != null &&
                    data['gstNumber'].toString().isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.domain_verification,
                    label: 'GST Number / Enrollment ID',
                    value: SecurityUtils.maskIdNumber(data['gstNumber']),
                  ),
                if (data['panNumber'] != null &&
                    data['panNumber'].toString().isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.credit_card,
                    label: 'PAN Number',
                    value: SecurityUtils.maskIdNumber(data['panNumber']),
                  ),
                if (data['businessAddress'] != null &&
                    data['businessAddress'].toString().isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.business,
                    label: 'Business Address',
                    value: data['businessAddress'],
                  ),
                _buildInfoRow(
                  icon: Icons.badge,
                  label: 'License Number',
                  value: data['license'] ??
                      data['licenseNumber'] ??
                      'Not provided',
                ),
                _buildInfoRow(
                  icon: Icons.category,
                  label: 'Specialization',
                  value: data['specialization'] ?? 'General Services',
                ),
                if (data['yearsInTransport'] != null)
                  _buildInfoRow(
                    icon: Icons.timeline,
                    label: 'Years in Transport Industry',
                    value: '${data['yearsInTransport']} years',
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Operating Information Card
        if (data['operatingRoutes'] != null ||
            data['vehicleTypesHandled'] != null ||
            data['branchOffices'] != null)
          Card(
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
                    'Operating Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ThemeService.textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (data['operatingRoutes'] != null)
                    _buildInfoRow(
                      icon: Icons.route,
                      label: 'Operating Routes',
                      value: _formatOperatingRoutes(data['operatingRoutes']),
                    ),
                  if (data['vehicleTypesHandled'] != null)
                    _buildInfoRow(
                      icon: Icons.local_shipping,
                      label: 'Vehicle Types Handled',
                      value: _formatList(data['vehicleTypesHandled']),
                    ),
                  if (data['branchOffices'] != null)
                    _buildInfoRow(
                      icon: Icons.location_city,
                      label: 'Branch Offices / Operating Cities',
                      value: _formatList(data['branchOffices']),
                    ),
                ],
              ),
            ),
          ),
      ],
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
              label: 'Primary Phone',
              value: data['phone'] ?? data['phoneNumber'] ?? 'Not provided',
              onTap: () => _makePhoneCall(data['phone'] ?? data['phoneNumber']),
            ),
            if (data['alternateNumber'] != null &&
                data['alternateNumber'].toString().isNotEmpty)
              _buildContactRow(
                icon: Icons.phone_android,
                label: 'Alternate Phone',
                value: data['alternateNumber'],
                onTap: () => _makePhoneCall(data['alternateNumber']),
              ),
            _buildContactRow(
              icon: Icons.email,
              label: 'Email',
              value: data['email'] ?? 'Not provided',
              onTap: () => _sendEmail(data['email']),
            ),
            if (data['website'] != null &&
                data['website'].toString().isNotEmpty)
              _buildContactRow(
                icon: Icons.language,
                label: 'Website',
                value: data['website'],
                onTap: () => _openWebsite(data['website']),
              ),
            if (data['languagesSpoken'] != null)
              _buildInfoRow(
                icon: Icons.translate,
                label: 'Languages Spoken',
                value: _formatList(data['languagesSpoken']),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(Map<String, dynamic> data) {
    final services = data['services'] as List<dynamic>? ?? [];

    return Column(
      children: [
        // Services Card
        Card(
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
        ),
        const SizedBox(height: 16),

        // Additional Information Card
        if (data['hearAboutUs'] != null ||
            data['reference1Name'] != null ||
            data['reference2Name'] != null)
          Card(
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
                    'Additional Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ThemeService.textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (data['hearAboutUs'] != null)
                    _buildInfoRow(
                      icon: Icons.info,
                      label: 'How they heard about us',
                      value: data['hearAboutUs'],
                    ),
                  if (data['reference1Name'] != null)
                    _buildInfoRow(
                      icon: Icons.person,
                      label: 'Reference 1',
                      value:
                          '${data['reference1Name']}${data['reference1Contact'] != null ? ' (${data['reference1Contact']})' : ''}',
                    ),
                  if (data['reference2Name'] != null)
                    _buildInfoRow(
                      icon: Icons.person,
                      label: 'Reference 2',
                      value:
                          '${data['reference2Name']}${data['reference2Contact'] != null ? ' (${data['reference2Contact']})' : ''}',
                    ),
                ],
              ),
            ),
          ),
      ],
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
                onPressed: () => _makePhoneCall(data['phone']),
                icon: const Icon(Icons.phone),
                label: const Text(
                  'Call',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _openWhatsApp(data['phone']),
                icon: const Icon(Icons.chat),
                label: const Text(
                  'WhatsApp',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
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
            label: Text('Report Issue'),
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
    if (phone != null && phone != 'Not provided' && phone.isNotEmpty) {
      try {
        final uri = Uri.parse('tel:$phone');
        // In a real app, you would use url_launcher: launchUrl(uri);
        NavigationService.to.showSnackBar(
          message: 'Opening phone app to call $phone',
          type: SnackBarType.info,
        );
      } catch (e) {
        NavigationService.to.showSnackBar(
          message: 'Could not make phone call',
          type: SnackBarType.error,
        );
      }
    } else {
      NavigationService.to.showSnackBar(
        message: 'Phone number not available',
        type: SnackBarType.warning,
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

  void _openWhatsApp(String? phone) {
    if (phone != null && phone != 'Not provided' && phone.isNotEmpty) {
      try {
        // Remove any non-digit characters except +
        final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
        final message = Uri.encodeComponent(
            'Hi, I found your contact through ABTA Directory. I\'m interested in your brokerage services.');
        final uri = Uri.parse('https://wa.me/$cleanPhone?text=$message');
        // In a real app, you would use url_launcher: launchUrl(uri);
        NavigationService.to.showSnackBar(
          message: 'Opening WhatsApp to contact $phone',
          type: SnackBarType.info,
        );
      } catch (e) {
        NavigationService.to.showSnackBar(
          message: 'Could not open WhatsApp',
          type: SnackBarType.error,
        );
      }
    } else {
      NavigationService.to.showSnackBar(
        message: 'Phone number not available for WhatsApp',
        type: SnackBarType.warning,
      );
    }
  }

  void _contactBroker(Map<String, dynamic> data) {
    _makePhoneCall(data['phone']);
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

  String _formatList(dynamic listData) {
    if (listData == null) return 'Not specified';
    if (listData is List) {
      return listData.isEmpty ? 'Not specified' : listData.join(', ');
    }
    return listData.toString();
  }

  String _formatOperatingRoutes(dynamic routes) {
    if (routes == null) return 'Not specified';

    if (routes is List) {
      if (routes.isEmpty) return 'Not specified';

      return routes
          .map((route) {
            if (route is Map) {
              final from = route['from'] ?? route['fromCity'] ?? '';
              final to = route['to'] ?? route['toCity'] ?? '';
              return '$from → $to';
            } else if (route is String) {
              // Handle string format like "Mumbai-Delhi" or malformed JSON strings
              if (route.contains('{') &&
                  route.contains('from:') &&
                  route.contains('to:')) {
                // Parse malformed JSON-like string
                try {
                  final fromMatch =
                      RegExp(r'from:\s*([^,}]+)').firstMatch(route);
                  final toMatch = RegExp(r'to:\s*([^,}]+)').firstMatch(route);

                  if (fromMatch != null && toMatch != null) {
                    final from = fromMatch.group(1)?.trim() ?? '';
                    final to = toMatch.group(1)?.trim() ?? '';
                    return '$from → $to';
                  }
                } catch (e) {
                  debugPrint('Error parsing route string: $e');
                }
              }

              // Handle legacy format like "Mumbai-Delhi"
              if (route.contains('-')) {
                final parts = route.split('-');
                if (parts.length >= 2) {
                  return '${parts[0].trim()} → ${parts[1].trim()}';
                }
              }

              return route;
            }
            return route.toString();
          })
          .where((route) => route.isNotEmpty && route != ' → ')
          .join(', ');
    }

    // Handle string format
    if (routes is String) {
      return _formatOperatingRoutes([routes]);
    }

    return routes.toString();
  }

  // Fetch actual rating from Firebase database
  Future<double> _getActualRating(Map<String, dynamic> data) async {
    try {
      final userId = data['id'] ?? data['userId'] ?? data['uid'];
      if (userId == null) return 0.0;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final docData = userDoc.data() as Map<String, dynamic>;
        final actualRating = docData['rating'];

        if (actualRating != null) {
          if (actualRating is num) {
            return actualRating.toDouble();
          } else if (actualRating is String) {
            return double.tryParse(actualRating) ?? 0.0;
          }
        }
      }
    } catch (e) {
      // Silent fallback on error
    }

    // Fallback to cached rating
    if (data['rating'] is num) {
      return (data['rating'] as num).toDouble();
    } else if (data['rating'] is String) {
      return double.tryParse(data['rating']) ?? 0.0;
    }
    return 0.0;
  }
}
