import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_type.dart';
import '../controllers/theme_service.dart';

class UserDatabaseTile extends StatelessWidget {
  final Map<String, dynamic> userData;
  final VoidCallback? onTap;

  const UserDatabaseTile({
    Key? key,
    required this.userData,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with user name and verification badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      userData['name'] ?? 'Unknown User',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (userData['verified'] == true)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // User type badge - prominently displayed
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getUserTypeColor(userData['userTypeDisplay'] ?? ''),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getUserTypeIcon(userData['userTypeDisplay'] ?? ''),
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      userData['userTypeDisplay'] ?? 'Unknown Type',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Contact information
              if (userData['phone'] != null &&
                  userData['phone'].toString().isNotEmpty)
                Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      size: 16,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      userData['phone'].toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

              if (userData['email'] != null &&
                  userData['email'].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.email,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          userData['email'].toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              if (userData['location'] != null &&
                  userData['location'].toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          userData['location'].toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              // User type specific information
              _buildUserTypeSpecificInfo(),

              const SizedBox(height: 8),

              // Footer with rating and join date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Rating
                  if (userData['rating'] != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          userData['rating'].toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                  // Join date
                  if (userData['joinedDate'] != null)
                    Text(
                      'Joined ${_formatDate(userData['joinedDate'])}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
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

  Widget _buildUserTypeSpecificInfo() {
    final userTypeDisplay = userData['userTypeDisplay'] ?? '';

    switch (userTypeDisplay) {
      case 'Truck Owner':
        return _buildTruckOwnerInfo();
      case 'Fleet Owner':
        return _buildFleetOwnerInfo();
      case 'Broker':
        return _buildBrokerInfo();
      case 'Transporter':
        return _buildTransporterInfo();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTruckOwnerInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (userData['vehicleType'] != null &&
            userData['vehicleType'] != 'Not specified')
          _buildInfoRow(
              Icons.local_shipping, 'Vehicle: ${userData['vehicleType']}'),
        if (userData['licenseNumber'] != null &&
            userData['licenseNumber'] != 'Not provided')
          _buildInfoRow(
              Icons.card_membership, 'License: ${userData['licenseNumber']}'),
      ],
    );
  }

  Widget _buildFleetOwnerInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (userData['companyName'] != null &&
            userData['companyName'] != 'Not specified')
          _buildInfoRow(Icons.business, 'Company: ${userData['companyName']}'),
        if (userData['fleetSize'] != null && userData['fleetSize'] != '0')
          _buildInfoRow(
              Icons.directions_car, 'Fleet Size: ${userData['fleetSize']}'),
      ],
    );
  }

  Widget _buildBrokerInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (userData['experience'] != null && userData['experience'] != '0')
          _buildInfoRow(
              Icons.work, 'Experience: ${userData['experience']} years'),
        if (userData['operatingAreas'] != null &&
            userData['operatingAreas'] != 'Not specified')
          _buildInfoRow(Icons.map, 'Areas: ${userData['operatingAreas']}'),
      ],
    );
  }

  Widget _buildTransporterInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (userData['companyName'] != null &&
            userData['companyName'] != 'Not specified')
          _buildInfoRow(Icons.business, 'Company: ${userData['companyName']}'),
        if (userData['serviceAreas'] != null &&
            userData['serviceAreas'] != 'Not specified')
          _buildInfoRow(
              Icons.room_service, 'Service Areas: ${userData['serviceAreas']}'),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.blue,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.blue,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getUserTypeColor(String userTypeDisplay) {
    switch (userTypeDisplay) {
      case 'Truck Owner':
        return Colors.orange;
      case 'Fleet Owner':
        return Colors.blue;
      case 'Broker':
        return Colors.teal;
      case 'Transporter':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getUserTypeIcon(String userTypeDisplay) {
    switch (userTypeDisplay) {
      case 'Truck Owner':
        return Icons.engineering;
      case 'Fleet Owner':
        return Icons.business;
      case 'Broker':
        return Icons.handshake;
      case 'Transporter':
        return Icons.local_shipping;
      default:
        return Icons.person;
    }
  }

  String _formatDate(dynamic date) {
    try {
      if (date == null) return '';

      DateTime dateTime;
      if (date is DateTime) {
        dateTime = date;
      } else if (date is String) {
        dateTime = DateTime.parse(date);
      } else {
        return '';
      }

      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays < 1) {
        return 'Today';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        return '${(difference.inDays / 7).floor()} weeks ago';
      } else if (difference.inDays < 365) {
        return '${(difference.inDays / 30).floor()} months ago';
      } else {
        return '${(difference.inDays / 365).floor()} years ago';
      }
    } catch (e) {
      return '';
    }
  }
}
