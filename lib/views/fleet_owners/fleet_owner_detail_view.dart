import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../brokers/rate_review_dialog.dart';
import '../../controllers/theme_service.dart';
import '../../services/review_service.dart';
import '../../widgets/review_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FleetOwnerDetailView extends StatelessWidget {
  final String name;
  final String phone;
  final int fleetSize;
  final String homeLocation;
  final String languagesSpoken;
  final int yearsOfExperience;
  final String preferredRoutes;
  final List<Map<String, String>> references;
  final String imageUrl;
  final String? email;
  final String? address;
  final String? companyName;
  final String? businessType;
  final String? registrationNumber;
  final String? operatingRoutes;
  final String? specialization;
  final String? website;
  final double? rating;
  final int? completedJobs;
  final String? experience;
  final String? businessRegistration;
  final int? yearsInBusiness;
  final String? userId; // Add userId for reviews

  const FleetOwnerDetailView({
    Key? key,
    required this.name,
    required this.phone,
    required this.fleetSize,
    required this.homeLocation,
    required this.languagesSpoken,
    required this.yearsOfExperience,
    required this.preferredRoutes,
    required this.references,
    this.imageUrl = '',
    this.email,
    this.address,
    this.companyName,
    this.businessType,
    this.registrationNumber,
    this.operatingRoutes,
    this.specialization,
    this.website,
    this.rating,
    this.completedJobs,
    this.experience,
    this.businessRegistration,
    this.yearsInBusiness,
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
              color: const Color(0xFF2563EB).withOpacity(0.2),
            ),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor:
                    AlwaysStoppedAnimation<Color>(const Color(0xFF2563EB)),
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
            const Color(0xFF2563EB).withOpacity(0.8),
            const Color(0xFF2563EB),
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
            _buildBusinessInfoSection(),
            const SizedBox(height: 16),
            _buildFleetInfoSection(),
            const SizedBox(height: 16),
            _buildContactSection(),
            const SizedBox(height: 16),
            if (references.isNotEmpty) _buildReferencesSection(),
            const SizedBox(height: 16),
            _buildActionButtons(context),
            const SizedBox(height: 24),
            // Add Reviews Section
            if (userId != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReviewsSection(
                  userId: userId!,
                  userType: 'fleet_owner',
                  userName: name,
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              // Show reviews section even without userId (for testing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReviewsSection(
                  userId:
                      'demo_fleet_owner_${name.hashCode}', // Generate a demo ID
                  userType: 'fleet_owner',
                  userName: name,
                ),
              ),
              const SizedBox(height: 24),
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
            const Color(0xFF2563EB).withOpacity(0.1),
            const Color(0xFF2563EB).withOpacity(0.05),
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
                color: const Color(0xFF2563EB).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2563EB), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.business,
                    color: const Color(0xFF2563EB),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Fleet Owner',
                    style: TextStyle(
                      fontSize: 16,
                      color: const Color(0xFF2563EB),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$fleetSize Vehicle${fleetSize > 1 ? 's' : ''} in Fleet',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF2563EB),
                  fontWeight: FontWeight.w600,
                ),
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
                      color: Colors.amber,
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
            if (completedJobs != null && completedJobs! > 0) ...[
              const SizedBox(height: 8),
              Text(
                '$completedJobs+ Completed Jobs',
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
        if (yearsInBusiness != null && yearsInBusiness! > 0)
          _buildInfoRow(
              Icons.timeline, 'Years in Business', '$yearsInBusiness years'),
      ],
    );
  }

  Widget _buildBusinessInfoSection() {
    return _buildSection(
      'Business Information',
      Icons.business_center,
      [
        if (companyName?.isNotEmpty == true)
          _buildInfoRow(Icons.business, 'Company Name', companyName!),
        if (businessType?.isNotEmpty == true)
          _buildInfoRow(Icons.category, 'Business Type', businessType!),
        if (registrationNumber?.isNotEmpty == true)
          _buildInfoRow(Icons.confirmation_number, 'Registration Number',
              registrationNumber!),
        if (businessRegistration?.isNotEmpty == true)
          _buildInfoRow(Icons.business_center, 'Business Registration',
              businessRegistration!),
        if (specialization?.isNotEmpty == true)
          _buildInfoRow(Icons.star, 'Specialization', specialization!),
      ],
    );
  }

  Widget _buildFleetInfoSection() {
    return _buildSection(
      'Fleet Information',
      Icons.local_shipping,
      [
        _buildInfoRow(
            Icons.directions_car, 'Fleet Size', '$fleetSize vehicles'),
        _buildInfoRow(Icons.route, 'Preferred Routes', preferredRoutes),
        if (operatingRoutes?.isNotEmpty == true)
          _buildInfoRow(Icons.map, 'Operating Routes', operatingRoutes!),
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
                Icon(icon, color: const Color(0xFF2563EB), size: 24),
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
                          ? const Color(0xFF2563EB)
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
                      color: const Color(0xFF2563EB),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                foregroundColor: const Color(0xFF2563EB),
                side: BorderSide(color: const Color(0xFF2563EB), width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
          'subject': 'Inquiry about fleet services - $name',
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
