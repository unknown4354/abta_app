import 'package:flutter/material.dart';
import '../models/smart_registration_form_fields.dart';
import '../models/user_type.dart';

/// Widget that displays information about smart field deduplication
class DeduplicationInfoWidget extends StatelessWidget {
  final Set<UserType> selectedRoles;

  const DeduplicationInfoWidget({
    Key? key,
    required this.selectedRoles,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (selectedRoles.length <= 1) {
      return const SizedBox.shrink();
    }

    final consolidationInfo =
        SmartRegistrationFormFields.getFieldConsolidationInfo(selectedRoles);

    if (consolidationInfo.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 0,
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blue.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: Colors.blue.shade700,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Smart Form Optimization',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ve eliminated duplicate questions by intelligently combining fields for your selected roles:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            ...consolidationInfo.entries.map((entry) => _buildConsolidationItem(
                  context,
                  entry.key,
                  entry.value,
                )),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade600,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Time saved: Approximately ${_calculateTimeSaved()} minutes',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsolidationItem(
      BuildContext context, String fieldKey, String description) {
    IconData icon;
    String title;

    switch (fieldKey) {
      case 'panNumber':
        icon = Icons.credit_card;
        title = 'PAN Number';
        break;
      case 'gstNumber':
        icon = Icons.domain_verification;
        title = 'GST Number';
        break;
      case 'businessAddress':
        icon = Icons.business;
        title = 'Business Address';
        break;
      case 'branchOffices':
        icon = Icons.location_city;
        title = 'Operating Locations';
        break;
      case 'vehicleTypes':
        icon = Icons.local_shipping;
        title = 'Vehicle Types';
        break;
      default:
        icon = Icons.merge_type;
        title = fieldKey;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.blue.shade600,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade800,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _calculateTimeSaved() {
    // Estimate time saved based on number of consolidated fields
    // Each duplicate field saves approximately 1-2 minutes
    int duplicatesEliminated = 0;

    // Count potential duplicates based on selected roles
    if (selectedRoles.contains(UserType.fleetOwner) &&
        (selectedRoles.contains(UserType.broker) ||
            selectedRoles.contains(UserType.transporter))) {
      duplicatesEliminated += 4; // PAN, GST, Business Address, Branch Offices
    }

    if (selectedRoles.contains(UserType.broker) &&
        selectedRoles.contains(UserType.transporter)) {
      duplicatesEliminated += 2; // Operating Routes, Vehicle Types
    }

    return duplicatesEliminated * 1; // 1 minute per duplicate eliminated
  }
}

/// Widget that shows the before/after comparison of form fields
class FormOptimizationPreviewWidget extends StatelessWidget {
  final Set<UserType> selectedRoles;

  const FormOptimizationPreviewWidget({
    Key? key,
    required this.selectedRoles,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (selectedRoles.length <= 1) {
      return const SizedBox.shrink();
    }

    final beforeFieldCount = _getBeforeFieldCount();
    final afterFieldCount = _getAfterFieldCount();
    final savedFields = beforeFieldCount - afterFieldCount;

    if (savedFields <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade50, Colors.blue.shade50],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.trending_down, color: Colors.green.shade700),
              const SizedBox(width: 8),
              Text(
                'Form Optimization Results',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildCountCard(
                  'Without Smart Logic',
                  beforeFieldCount,
                  Colors.red.shade100,
                  Colors.red.shade700,
                  Icons.clear,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward, color: Colors.grey.shade600),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCountCard(
                  'With Smart Logic',
                  afterFieldCount,
                  Colors.green.shade100,
                  Colors.green.shade700,
                  Icons.check,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.savings, color: Colors.green.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Eliminated $savedFields duplicate fields',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountCard(
      String title, int count, Color bgColor, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: textColor, size: 24),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  int _getBeforeFieldCount() {
    // Calculate how many fields would be shown without smart deduplication
    int count = SmartRegistrationFormFields.commonFields.length;

    for (final role in selectedRoles) {
      switch (role) {
        case UserType.driver:
          count += SmartRegistrationFormFields.driverFields.length;
          break;
        case UserType.fleetOwner:
          count += SmartRegistrationFormFields.fleetOwnerFields.length;
          break;
        case UserType.broker:
          count += SmartRegistrationFormFields.brokerFields.length;
          break;
        case UserType.transporter:
          count += SmartRegistrationFormFields.transporterFields.length;
          break;
      }
    }

    return count;
  }

  int _getAfterFieldCount() {
    // Calculate actual field count with smart deduplication
    return SmartRegistrationFormFields.getCombinedFields(selectedRoles).length;
  }
}
