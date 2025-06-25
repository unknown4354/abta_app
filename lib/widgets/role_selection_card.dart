import 'package:flutter/material.dart';
import '../models/user_type.dart';

class RoleSelectionCard extends StatelessWidget {
  final UserType userType;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleSelectionCard({
    Key? key,
    required this.userType,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final cardColor = isSelected
        ? primaryColor.withOpacity(0.1)
        : Theme.of(context).cardColor;
    final borderColor = isSelected ? primaryColor : Colors.grey.shade300;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: isSelected ? 4 : 2,
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getIconColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getIcon(),
                    size: 32,
                    color: _getIconColor(),
                  ),
                ),

                const SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            userType.displayName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? primaryColor : null,
                                ),
                          ),
                          const Spacer(),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        userType.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const SizedBox(height: 12),
                      // Example fields
                      Text(
                        'Key information required:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        children: _getKeyFields().take(3).map((field) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getIconColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              field,
                              style: TextStyle(
                                fontSize: 11,
                                color: _getIconColor(),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIcon() {
    switch (userType) {
      case UserType.driver:
        return Icons.engineering;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.handshake;
      case UserType.transporter:
        return Icons.local_shipping;
    }
  }

  Color _getIconColor() {
    switch (userType) {
      case UserType.driver:
        return const Color(0xFFEA580C);
      case UserType.fleetOwner:
        return const Color(0xFF2563EB);
      case UserType.broker:
        return Colors.teal;
      case UserType.transporter:
        return Colors.purple;
    }
  }

  List<String> _getKeyFields() {
    switch (userType) {
      case UserType.driver:
        return ['License Number', 'Truck Type', 'Experience'];
      case UserType.fleetOwner:
        return ['Fleet Size', 'GST/Transporter ID', 'Vehicle Types'];
      case UserType.broker:
        return ['GST Number', 'Operating Routes', 'Vehicle Types'];
      case UserType.transporter:
        return ['GST Number', 'Operating Routes', 'Service Type'];
    }
  }
}
