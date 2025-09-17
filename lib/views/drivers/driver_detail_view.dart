import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../brokers/rate_review_dialog.dart';
import '../../controllers/theme_service.dart';
import '../../services/review_service.dart';
import '../../widgets/review_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DriverDetailView extends StatelessWidget {
  final String name;
  final String phone;
  final String licenseNumber;
  final String homeLocation;
  final String languagesSpoken;
  final int yearsOfExperience;
  final String preferredTruckType;
  final String preferredRoutes;
  final List<Map<String, String>> references;
  final String imageUrl;
  final String? email;
  final String? address;
  final String? vehicleNumber;
  final String? vehicleType;
  final String? capacity;
  final String? modelYear;
  final String? fuelType;
  final String? ownershipType;
  final String? website;
  final double? rating;
  final int? completedTrips;
  final String? experience;
  final String? emergencyContact;
  final String? userId; // Add userId for reviews

  const DriverDetailView({
    Key? key,
    required this.name,
    required this.phone,
    required this.licenseNumber,
    required this.homeLocation,
    required this.languagesSpoken,
    required this.yearsOfExperience,
    required this.preferredTruckType,
    required this.preferredRoutes,
    required this.references,
    this.imageUrl = '',
    this.email,
    this.address,
    this.vehicleNumber,
    this.vehicleType,
    this.capacity,
    this.modelYear,
    this.fuelType,
    this.ownershipType,
    this.website,
    this.rating,
    this.completedTrips,
    this.experience,
    this.emergencyContact,
    this.userId, // Add userId parameter
  }) : super(key: key);

  Widget _buildProfileImage() {
    if (imageUrl.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          width: 120,
          height: 120,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF3B82F6).withOpacity(0.2),
            ),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor:
                    AlwaysStoppedAnimation<Color>(const Color(0xFF3B82F6)),
              ),
            ),
          ),
          errorWidget: (context, url, error) => _buildDefaultAvatar(),
        ),
      );
    } else {
      return _buildDefaultAvatar();
    }
  }

  Widget _buildDefaultAvatar() {
    final initials = _getInitials(name);

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            const Color(0xFF60A5FA).withOpacity(0.8),
            const Color(0xFF3B82F6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    // Initialize ReviewService
    Get.put(ReviewService());

    return Scaffold(
      appBar: AppBar(
        title: Text(name, style: TextStyle(color: ThemeService.textColor)),
        backgroundColor: ThemeService.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: ThemeService.iconColor),
        actions: [
          IconButton(
            icon: Icon(Icons.share, color: ThemeService.iconColor),
            onPressed: () => _shareProfile(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 16),
            _buildBasicInfoSection(),
            const SizedBox(height: 16),
            _buildVehicleInfoSection(),
            const SizedBox(height: 16),
            _buildProfessionalInfoSection(),
            const SizedBox(height: 16),
            _buildContactSection(),
            const SizedBox(height: 16),
            if (references.isNotEmpty) _buildReferencesSection(),
            const SizedBox(height: 16),
            _buildStatsSection(),
            const SizedBox(height: 16),
            _buildActionButtons(context),
            const SizedBox(height: 24),
            // Add Reviews Section
            if (userId != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReviewsSection(
                  userId: userId!,
                  userType: 'driver',
                  userName: name,
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              // Show reviews section even without userId (for testing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReviewsSection(
                  userId: 'demo_driver_${name.hashCode}', // Generate a demo ID
                  userType: 'driver',
                  userName: name,
                ),
              ),
              // Bottom safe area padding
              SizedBox(height: MediaQuery.of(context).padding.bottom + 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3B82F6).withOpacity(0.1),
            const Color(0xFF3B82F6).withOpacity(0.05),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: _buildProfileImage(),
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: ThemeService.textColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.engineering,
                    color: const Color(0xFF3B82F6),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Driver',
                    style: TextStyle(
                      fontSize: 16,
                      color: const Color(0xFF3B82F6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (rating != null && rating! > 0) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ...List.generate(5, (index) {
                    return Icon(
                      index < rating!.floor()
                          ? Icons.star
                          : index < rating!
                              ? Icons.star_half
                              : Icons.star_border,
                      color: const Color(0xFFF59E0B),
                      size: 20,
                    );
                  }),
                  const SizedBox(width: 8),
                  Text(
                    '${rating!.toStringAsFixed(1)} Rating',
                    style: TextStyle(
                      color: ThemeService.textColor.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
            if (completedTrips != null && completedTrips! > 0) ...[
              const SizedBox(height: 8),
              Text(
                '$completedTrips+ Completed Trips',
                style: TextStyle(
                  color: ThemeService.textColor.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return _buildSection(
      'Basic Information',
      Icons.person,
      [
        _buildInfoRow(Icons.location_on, 'Home Location', homeLocation),
        _buildInfoRow(Icons.language, 'Languages', languagesSpoken),
        _buildInfoRow(Icons.work, 'Experience', '$yearsOfExperience years'),
        if (emergencyContact?.isNotEmpty == true)
          _buildInfoRow(
              Icons.emergency, 'Emergency Contact', emergencyContact!),
      ],
    );
  }

  Widget _buildVehicleInfoSection() {
    return _buildSection(
      'Vehicle Information',
      Icons.local_shipping,
      [
        if (vehicleNumber?.isNotEmpty == true)
          _buildInfoRow(
              Icons.confirmation_number, 'Vehicle Number', vehicleNumber!),
        if (vehicleType?.isNotEmpty == true)
          _buildInfoRow(Icons.local_shipping, 'Vehicle Type', vehicleType!),
        _buildInfoRow(
            Icons.local_shipping, 'Preferred Truck Type', preferredTruckType),
        if (capacity?.isNotEmpty == true)
          _buildInfoRow(Icons.scale, 'Capacity', capacity!),
        if (modelYear?.isNotEmpty == true)
          _buildInfoRow(Icons.calendar_today, 'Model Year', modelYear!),
        if (fuelType?.isNotEmpty == true)
          _buildInfoRow(Icons.local_gas_station, 'Fuel Type', fuelType!),
        if (ownershipType?.isNotEmpty == true)
          _buildInfoRow(Icons.business, 'Ownership', ownershipType!),
      ],
    );
  }

  Widget _buildProfessionalInfoSection() {
    return _buildSection(
      'Professional Details',
      Icons.badge,
      [
        if (licenseNumber.isNotEmpty && licenseNumber != 'N/A')
          _buildInfoRow(Icons.card_membership, 'License Number', licenseNumber),
        _buildInfoRow(Icons.route, 'Preferred Routes', preferredRoutes),
      ],
    );
  }

  Widget _buildContactSection() {
    return _buildSection(
      'Contact Information',
      Icons.contact_phone,
      [
        _buildInfoRow(Icons.phone, 'Phone', phone,
            isClickable: true, onTap: () => _makePhoneCall()),
        if (email?.isNotEmpty == true)
          _buildInfoRow(Icons.email, 'Email', email!,
              isClickable: true, onTap: () => _sendEmail()),
        if (website?.isNotEmpty == true)
          _buildInfoRow(Icons.language, 'Website', website!,
              isClickable: true, onTap: () => _openWebsite()),
        if (address?.isNotEmpty == true)
          _buildInfoRow(Icons.location_on, 'Address', address!),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeService.isDarkMode ? Color(0xFF1E1E1E) : Color(0xFFF8FAFE),
            ThemeService.isDarkMode ? Color(0xFF2D2D2D) : Color(0xFFF0F4FF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Color(0xFF2196F3).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              '$yearsOfExperience',
              'Years Experience',
              Icons.timeline,
              const Color(0xFF1E40AF),
            ),
          ),
          Container(
            width: 1,
            height: 60,
            color: const Color(0xFF1E40AF).withOpacity(0.2),
          ),
          Expanded(
            child: _buildStatItem(
              rating != null ? rating!.toStringAsFixed(1) : '5.0',
              'Rating',
              Icons.star,
              const Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: ThemeService.textColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: ThemeService.textColor.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildReferencesSection() {
    return _buildSection(
      'References',
      Icons.contacts,
      references.map((ref) => _buildReferenceRow(ref)).toList(),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ThemeService.dividerColor.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF3B82F6), size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {bool isClickable = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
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
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: isClickable ? onTap : null,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      color: isClickable
                          ? Color(0xFF2196F3)
                          : ThemeService.textColor,
                      fontWeight: FontWeight.w500,
                      decoration: isClickable ? TextDecoration.underline : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceRow(Map<String, String> ref) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ThemeService.isDarkMode
            ? Colors.grey.shade800.withOpacity(0.3)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.person, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ref['name'] ?? 'Unknown',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: () => _makePhoneCall(ref['phone']),
                  child: Text(
                    ref['phone'] ?? 'N/A',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF2196F3),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.phone, color: Colors.green, size: 20),
            onPressed: () => _makePhoneCall(ref['phone']),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ThemeService.dividerColor.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _makePhoneCall(),
                  icon: Icon(Icons.phone, size: 20),
                  label: Text(
                    'Call',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openWhatsApp(),
                  icon: Icon(Icons.chat, size: 20),
                  label: Text(
                    'WhatsApp',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Message functionality
                    Get.snackbar(
                      'Message',
                      'Message feature coming soon',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: const Color(0xFF3B82F6).withOpacity(0.1),
                      colorText: const Color(0xFF1E40AF),
                    );
                  },
                  icon: Icon(Icons.message, size: 20),
                  label: Text(
                    'Message',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const RateReviewDialog(),
                );
              },
              icon: Icon(Icons.star_border, size: 20),
              label: Text(
                'Rate & Review',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF3B82F6),
                side: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: const Color(0xFF3B82F6).withOpacity(0.05),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Action methods
  void _makePhoneCall([String? phoneNumber]) async {
    final number = phoneNumber ?? phone;
    if (number.isNotEmpty && number != 'N/A') {
      final Uri phoneUri = Uri(scheme: 'tel', path: number);
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    }
  }

  void _openWhatsApp() async {
    if (phone.isNotEmpty && phone != 'N/A') {
      // Remove any non-numeric characters except +
      String cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');

      // Remove + from the beginning for WhatsApp URL
      if (cleanPhone.startsWith('+')) {
        cleanPhone = cleanPhone.substring(1);
      }

      final Uri whatsappUri = Uri.parse('https://wa.me/$cleanPhone');
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      }
    }
  }

  void _sendEmail() async {
    if (email?.isNotEmpty == true) {
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: email!,
        queryParameters: {
          'subject': 'Inquiry about transport services - $name',
        },
      );
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      }
    }
  }

  void _openWebsite() async {
    if (website?.isNotEmpty == true) {
      Uri websiteUri;
      if (website!.startsWith('http://') || website!.startsWith('https://')) {
        websiteUri = Uri.parse(website!);
      } else {
        websiteUri = Uri.parse('https://$website');
      }

      if (await canLaunchUrl(websiteUri)) {
        await launchUrl(websiteUri, mode: LaunchMode.externalApplication);
      }
    }
  }

  void _shareProfile(BuildContext context) {
    // Implement share functionality
    // This could share contact details or a link to the profile
  }
}
