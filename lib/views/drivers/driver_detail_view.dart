import 'package:flutter/material.dart';
import '../brokers/rate_review_dialog.dart';
import '../../controllers/theme_service.dart';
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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name, style: TextStyle(color: ThemeService.textColor)),
        backgroundColor: ThemeService.backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: ThemeService.iconColor),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 56,
                backgroundColor: ThemeService.isDarkMode
                    ? Colors.grey.shade800
                    : Colors.grey.shade200,
                backgroundImage: imageUrl.isNotEmpty
                    ? CachedNetworkImageProvider(imageUrl) as ImageProvider
                    : null,
                child: imageUrl.isEmpty
                    ? Icon(Icons.person,
                        size: 56,
                        color: ThemeService.isDarkMode
                            ? Colors.grey.shade300
                            : Colors.grey.shade700)
                    : null,
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Phone', phone),
              _buildDetailRow('Driving License Number', licenseNumber),
              _buildDetailRow('Home Location', homeLocation),
              _buildDetailRow('Languages Spoken', languagesSpoken),
              _buildDetailRow(
                'Years of Experience',
                yearsOfExperience.toString(),
              ),
              _buildDetailRow('Preferred Truck Type', preferredTruckType),
              _buildDetailRow('Preferred Routes', preferredRoutes),
              Divider(height: 40, color: ThemeService.dividerColor),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'References',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: ThemeService.textColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...references.map(
                (ref) => _buildReferenceRow(ref['name']!, ref['phone']!),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: ThemeService.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Call Driver',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => const RateReviewDialog(),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ThemeService.primaryColor,
                        side: BorderSide(color: ThemeService.primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Rate & Review',
                        style: TextStyle(
                          fontSize: 16,
                          color: ThemeService.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
              color: ThemeService.textColor,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: ThemeService.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceRow(String name, String phone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: 16,
              color: ThemeService.textColor,
            ),
          ),
          Text(
            phone,
            style: TextStyle(
              fontSize: 16,
              color: ThemeService.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
