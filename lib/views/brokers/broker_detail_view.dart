import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart';
import '../brokers/rate_review_dialog.dart';
import '../../controllers/theme_service.dart';
import '../../services/review_service.dart';
import '../../widgets/review_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../utils/security_utils.dart';

class BrokerDetailView extends StatelessWidget {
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
  final String? companyName;
  final String? brokerLicense;
  final String? operatingAreas;
  final String? specialization;
  final String? website;
  final double? rating;
  final int? completedJobs;
  final String? experience;
  final String? businessRegistration;
  final String? userId; // Add userId for reviews

  const BrokerDetailView({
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
    this.companyName,
    this.brokerLicense,
    this.operatingAreas,
    this.specialization,
    this.website,
    this.rating,
    this.completedJobs,
    this.experience,
    this.businessRegistration,
    this.userId, // Add userId parameter
  }) : super(key: key);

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
            _buildProfessionalInfoSection(),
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
                  userType: 'broker',
                  userName: name,
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              // Show reviews section even without userId (for testing)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ReviewsSection(
                  userId: 'demo_broker_${name.hashCode}', // Generate a demo ID
                  userType: 'broker',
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
            Colors.teal.withOpacity(0.1),
            Colors.teal.withOpacity(0.05),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: ThemeService.isDarkMode
                  ? Colors.grey.shade800
                  : Colors.grey.shade200,
              backgroundImage: imageUrl.isNotEmpty
                  ? CachedNetworkImageProvider(imageUrl) as ImageProvider
                  : null,
              child: imageUrl.isEmpty
                  ? Icon(
                      Icons.business,
                      size: 60,
                      color: ThemeService.isDarkMode
                          ? Colors.grey.shade300
                          : Colors.grey.shade700,
                    )
                  : null,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.handshake,
                  color: Colors.teal,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Broker',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.teal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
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
        _buildInfoRow(Icons.location_on, 'Location', homeLocation),
        _buildInfoRow(Icons.language, 'Languages', languagesSpoken),
        _buildInfoRow(Icons.work, 'Experience', '$yearsOfExperience years'),
        if (companyName?.isNotEmpty == true)
          _buildInfoRow(Icons.business, 'Company', companyName!),
      ],
    );
  }

  Widget _buildProfessionalInfoSection() {
    return _buildSection(
      'Professional Details',
      Icons.business_center,
      [
        if (licenseNumber.isNotEmpty && licenseNumber != 'N/A')
          _buildInfoRow(Icons.badge, 'License Number',
              SecurityUtils.maskIdNumber(licenseNumber)),
        if (brokerLicense?.isNotEmpty == true)
          _buildInfoRow(Icons.verified, 'Broker License', brokerLicense!),
        if (businessRegistration?.isNotEmpty == true)
          _buildInfoRow(Icons.business_center, 'Business Registration',
              businessRegistration!),
        _buildInfoRow(
            Icons.local_shipping, 'Preferred Truck Type', preferredTruckType),
        _buildInfoRow(Icons.route, 'Preferred Routes', preferredRoutes),
        if (operatingAreas?.isNotEmpty == true)
          _buildInfoRow(Icons.map, 'Operating Areas', operatingAreas!),
        if (specialization?.isNotEmpty == true)
          _buildInfoRow(Icons.star, 'Specialization', specialization!),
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
                Icon(icon, color: Colors.teal, size: 24),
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
                      color: isClickable ? Colors.teal : ThemeService.textColor,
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
                      color: Colors.teal,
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
                foregroundColor: Colors.teal,
                side: BorderSide(color: Colors.teal, width: 2),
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
