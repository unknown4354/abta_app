import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../controllers/theme_service.dart';
import '../../services/navigation_service.dart';
import '../../services/review_service.dart';
import '../../widgets/review_widgets.dart';
import '../../themes/app_theme.dart';
import '../../utils/security_utils.dart';

class DriverDetailsView extends StatelessWidget {
  const DriverDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the driver data passed from the search results
    final Map<String, dynamic> driverData = Get.arguments ?? {};

    // Initialize ReviewService
    Get.put(ReviewService());

    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      appBar: AppBar(
        title: Text(
          driverData['name'] ?? 'Driver Details',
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
            onPressed: () => _shareDriverDetails(driverData),
          ),
          IconButton(
            icon: Icon(Icons.favorite_border, color: ThemeService.textColor),
            onPressed: () => _addToFavorites(driverData),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Driver Profile Header
            _buildProfileHeader(driverData),
            const SizedBox(height: 24),

            // Key Information Cards
            _buildKeyInfoSection(driverData),
            const SizedBox(height: 24),

            // Contact Information
            _buildContactSection(driverData),
            const SizedBox(height: 24),

            // Vehicle Information
            _buildVehicleSection(driverData),
            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(driverData),
            const SizedBox(height: 24),

            // Add Reviews Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ReviewsSection(
                userId: driverData['id'] ??
                    driverData['userId'] ??
                    driverData['uid'] ??
                    'demo_driver_${driverData['name']?.hashCode ?? DateTime.now().millisecondsSinceEpoch}',
                userType: 'driver',
                userName: driverData['name'] ?? 'Unknown Driver',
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
                    color: ThemeService.getThemedColor(
                      lightColor: AppColors.driverPrimary.withOpacity(0.1),
                      darkColor: AppColors.driverPrimaryDark.withOpacity(0.1),
                    ),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: ThemeService.getThemedColor(
                      lightColor: AppColors.driverPrimary,
                      darkColor: AppColors.driverPrimaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['name'] ?? 'Unknown Driver',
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
                          iconColor: ThemeService.getThemedColor(
                            lightColor: AppColors.ratingGold,
                            darkColor: AppColors.ratingGoldDark,
                          ),
                          title: 'Rating',
                          value: rating.toStringAsFixed(1),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (_hasExperienceData(data)) ...[
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.work,
                      iconColor: ThemeService.getThemedColor(
                        lightColor: AppColors.driverSecondary,
                        darkColor: AppColors.driverSecondaryDark,
                      ),
                      title: 'Experience',
                      value: _getExperienceText(data),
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
      padding: const EdgeInsets.all(12),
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
    // Get vehicle types from truckTypePreference or vehicleType
    String vehicleTypes = 'Not specified';
    if (data['truckTypePreference'] != null &&
        data['truckTypePreference'] is List) {
      List<dynamic> truckTypes = data['truckTypePreference'] as List;
      if (truckTypes.isNotEmpty) {
        vehicleTypes = truckTypes.join(', ');
      }
    } else if (data['vehicleType'] != null) {
      vehicleTypes = data['vehicleType'];
    }

    // Get route information from location or operating routes
    String primaryRoute = 'Not specified';
    if (data['location'] != null && data['location'].toString().isNotEmpty) {
      primaryRoute = data['location'];
    } else if (data['operatingRoutes'] != null) {
      primaryRoute = 'Multiple Routes';
    }

    return Column(
      children: [
        // Driver Information Card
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
                  'Driver Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: FontAwesomeIcons.truck,
                        iconColor: ThemeService.getThemedColor(
                          lightColor: AppColors.driverPrimary,
                          darkColor: AppColors.driverPrimaryDark,
                        ),
                        title: 'Vehicle Preference',
                        value: vehicleTypes,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.route,
                        iconColor: ThemeService.getThemedColor(
                          lightColor: AppColors.callAction,
                          darkColor: AppColors.callActionDark,
                        ),
                        title: 'Primary Route',
                        value: primaryRoute,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.card_membership,
                        iconColor: Colors.blue,
                        title: 'License Status',
                        value: _getLicenseStatus(data),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCard(
                        icon: Icons.verified_user,
                        iconColor: Colors.purple,
                        title: 'Police Verification',
                        value: _getPoliceVerification(data),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Personal Information Card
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
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                if (data['homeAddress'] != null &&
                    data['homeAddress'].toString().isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.home,
                    label: 'Home Address',
                    value: data['homeAddress'],
                  ),
                if (data['aadhaarNumber'] != null &&
                    data['aadhaarNumber'].toString().isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.credit_card,
                    label: 'Aadhaar Number',
                    value: SecurityUtils.maskIdNumberFormatted(data['aadhaarNumber']),
                  ),
                if (data['panNumber'] != null &&
                    data['panNumber'].toString().isNotEmpty)
                  _buildInfoRow(
                    icon: Icons.credit_card,
                    label: 'PAN Number',
                    value: SecurityUtils.maskIdNumber(data['panNumber']),
                  ),
                _buildInfoRow(
                  icon: Icons.card_membership,
                  label: 'Driving License',
                  value: SecurityUtils.maskIdNumber(_getLicenseNumber(data)),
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
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: ThemeService.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
              textAlign: TextAlign.center,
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
            _buildContactItem(
              icon: Icons.phone,
              title: 'Primary Phone',
              value: data['phone'] ?? data['phoneNumber'] ?? 'Not provided',
              onTap: () => _makePhoneCall(data['phone'] ?? data['phoneNumber']),
            ),
            if (data['alternateNumber'] != null &&
                data['alternateNumber'].toString().isNotEmpty)
              _buildContactItem(
                icon: Icons.phone_android,
                title: 'Alternate Phone',
                value: data['alternateNumber'],
                onTap: () => _makePhoneCall(data['alternateNumber']),
              ),
            if (data['email'] != null && data['email'].toString().isNotEmpty)
              _buildContactItem(
                icon: Icons.email,
                title: 'Email',
                value: data['email'],
                onTap: () => _sendEmail(data['email']),
              ),
            _buildContactItem(
              icon: Icons.language,
              title: 'Languages Spoken',
              value: _getLanguagesText(data),
            ),
            if (data['hearAboutUs'] != null)
              _buildContactItem(
                icon: Icons.info,
                title: 'How they heard about us',
                value: data['hearAboutUs'],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.blue, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: ThemeService.textColor,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleSection(Map<String, dynamic> data) {
    return Column(
      children: [
        // License & Experience Card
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
                  'License & Experience',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildVehicleInfo(
                          'License Number', _getLicenseNumber(data)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildVehicleInfo('Driving Experience',
                          _getDrivingExperienceText(data)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildVehicleInfo(
                          'Police Verification', _getPoliceVerification(data)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildVehicleInfo(
                          'Verification Status', _getVerificationStatus(data)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // References Card
        if (data['reference1Name'] != null || data['reference2Name'] != null)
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
                    'Industry References',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ThemeService.textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (data['reference1Name'] != null)
                    _buildContactItem(
                      icon: Icons.person,
                      title: 'Reference 1',
                      value:
                          '${data['reference1Name']}${data['reference1Contact'] != null ? ' (${data['reference1Contact']})' : ''}',
                      onTap: data['reference1Contact'] != null
                          ? () => _makePhoneCall(data['reference1Contact'])
                          : null,
                    ),
                  if (data['reference2Name'] != null)
                    _buildContactItem(
                      icon: Icons.person,
                      title: 'Reference 2',
                      value:
                          '${data['reference2Name']}${data['reference2Contact'] != null ? ' (${data['reference2Contact']})' : ''}',
                      onTap: data['reference2Contact'] != null
                          ? () => _makePhoneCall(data['reference2Contact'])
                          : null,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVehicleInfo(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: ThemeService.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> data) {
    return Row(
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
              backgroundColor: ThemeService.getThemedColor(
                lightColor: AppColors.callAction,
                darkColor: AppColors.callActionDark,
              ),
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
    );
  }

  // Action methods
  void _shareDriverDetails(Map<String, dynamic> data) {
    NavigationService.to.showSnackBar(
      message: 'Sharing driver details: ${data['name']}',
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
    if (email != null && email != 'Not provided' && email.isNotEmpty) {
      try {
        final uri = Uri.parse('mailto:$email');
        // In a real app, you would use url_launcher: launchUrl(uri);
        NavigationService.to.showSnackBar(
          message: 'Opening email app to send email to $email',
          type: SnackBarType.info,
        );
      } catch (e) {
        NavigationService.to.showSnackBar(
          message: 'Could not open email app',
          type: SnackBarType.error,
        );
      }
    } else {
      NavigationService.to.showSnackBar(
        message: 'Email address not available',
        type: SnackBarType.warning,
      );
    }
  }

  void _openWhatsApp(String? phone) {
    if (phone != null && phone != 'Not provided' && phone.isNotEmpty) {
      try {
        // Remove any non-digit characters except +
        final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
        final message = Uri.encodeComponent(
            'Hi, I found your contact through ABTA Directory. I\'m interested in your driving services.');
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

  void _sendMessage(Map<String, dynamic> data) {
    _openWhatsApp(data['phone']);
  }

  String _getLanguagesText(Map<String, dynamic> data) {
    if (data['languagesSpoken'] != null && data['languagesSpoken'] is List) {
      List<dynamic> languages = data['languagesSpoken'] as List;
      if (languages.isNotEmpty) {
        return languages.join(', ');
      }
    } else if (data['languages'] != null) {
      return data['languages'].toString();
    }
    return 'Not specified';
  }

  String _getLicenseNumber(Map<String, dynamic> data) {
    return data['drivingLicenseNumber']?.toString() ?? 'Not provided';
  }

  String _getExperienceText(Map<String, dynamic> data) {
    if (data['drivingExperience'] != null) {
      return '${data['drivingExperience']} years';
    } else if (data['yearsInTransport'] != null) {
      return '${data['yearsInTransport']} years';
    } else if (data['experience'] != null) {
      return '${data['experience']} years';
    }
    return 'Not specified';
  }

  String _getPoliceVerification(Map<String, dynamic> data) {
    return data['policeVerification']?.toString() ?? 'Not specified';
  }

  String _getVerificationStatus(Map<String, dynamic> data) {
    String status = data['verificationStatus']?.toString() ?? 'pending';
    // Capitalize and format the status
    switch (status.toLowerCase()) {
      case 'verified':
        return 'Verified ✓';
      case 'in_review':
        return 'In Review';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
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

  String _getDrivingExperienceText(Map<String, dynamic> data) {
    if (data['drivingExperience'] != null) {
      return '${data['drivingExperience']} years';
    }
    return _getExperienceText(data);
  }

  String _getLicenseStatus(Map<String, dynamic> data) {
    if (data['drivingLicenseNumber'] != null &&
        data['drivingLicenseNumber'].toString().isNotEmpty) {
      return 'Valid License';
    }
    return 'Not Provided';
  }

  bool _hasExperienceData(Map<String, dynamic> data) {
    return data['drivingExperience'] != null ||
        data['yearsInTransport'] != null ||
        data['experience'] != null;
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
