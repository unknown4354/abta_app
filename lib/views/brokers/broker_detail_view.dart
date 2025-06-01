import 'package:flutter/material.dart';
import 'rate_review_dialog.dart';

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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 56,
                backgroundImage: imageUrl.isNotEmpty
                    ? NetworkImage(imageUrl)
                    : null,
                child: imageUrl.isEmpty
                    ? const Icon(Icons.person, size: 56)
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
              const Divider(height: 40),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'References',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
                        backgroundColor: Colors.blue,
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
                        side: const BorderSide(color: Colors.blue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Rate & Review',
                        style: TextStyle(fontSize: 16, color: Colors.blue),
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
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          ),
          Flexible(child: Text(value, style: const TextStyle(fontSize: 16))),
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
          Text(name, style: const TextStyle(fontSize: 16)),
          Text(phone, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
