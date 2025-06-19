import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/navigation_service.dart';
import '../../models/user_type.dart';
import '../../widgets/simple_ui_components.dart';

class HomeViewSimplified extends StatefulWidget {
  const HomeViewSimplified({Key? key}) : super(key: key);

  @override
  State<HomeViewSimplified> createState() => _HomeViewSimplifiedState();
}

class _HomeViewSimplifiedState extends State<HomeViewSimplified> {
  /// Safe navigation to unified search with user type
  void _navigateToSearch(UserType userType, String title) {
    try {
      Get.toNamed('/search', arguments: {'userType': userType});
      showSimpleSnackBar(
        message: 'Searching for $title...',
        isSuccess: true,
      );
    } catch (e) {
      showSimpleSnackBar(
        message: 'Sorry, there was a problem. Please try again.',
        isSuccess: false,
      );
    }
  }

  /// Safe navigation for bottom nav
  void _navigateToRoute(String routeName, String title) {
    try {
      Get.toNamed(routeName);
    } catch (e) {
      showSimpleSnackBar(
        message: 'Sorry, could not open $title. Please try again.',
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            _buildSimpleHeader(context, theme),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome section
                    _buildWelcomeSection(theme),

                    const SizedBox(height: 24),

                    // Clear instructions
                    _buildInstructions(theme),

                    const SizedBox(height: 24),

                    // Service Selection Cards
                    _buildServiceCards(context, theme),

                    const SizedBox(height: 24),

                    // Quick Actions
                    _buildQuickActions(context, theme),

                    const SizedBox(height: 100), // Space for bottom nav
                  ],
                ),
              ),
            ),

            // Simple Bottom Navigation
            _buildSimpleBottomNav(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleHeader(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // App Info with clear branding
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping,
                      size: 32,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ABTA Directory',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                            fontSize: 22,
                          ),
                        ),
                        Text(
                          'Find Transport Services',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Simple help button
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: IconButton(
              icon: Icon(
                Icons.help,
                color: theme.colorScheme.primary,
                size: 28,
              ),
              onPressed: () => _navigateToRoute('/help', 'Help'),
              tooltip: 'Get Help',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome! 👋',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onBackground,
            fontSize: 28,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Find the right transport service for your needs. We help connect truck drivers, fleet owners, brokers, and transporters across India.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildInstructions(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb,
            color: theme.colorScheme.primary,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How to use this app:',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose the type of service you need below. Each option will show you relevant contacts and services.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCards(BuildContext context, ThemeData theme) {
    final services = [
      {
        'title': 'Find Truck Drivers',
        'description':
            'Professional drivers for your transport needs. Find experienced drivers who can handle your goods safely.',
        'icon': Icons.person,
        'color': Colors.orange,
        'userType': UserType.driver,
      },
      {
        'title': 'Find Fleet Owners',
        'description':
            'Companies with multiple trucks for large shipments. Perfect for big orders and regular transport needs.',
        'icon': Icons.business,
        'color': Colors.blue,
        'userType': UserType.fleetOwner,
      },
      {
        'title': 'Find Brokers',
        'description':
            'Intermediaries who arrange transport services. They can help you find the right transport at good prices.',
        'icon': Icons.handshake,
        'color': Colors.teal,
        'userType': UserType.broker,
      },
      {
        'title': 'Find Transporters',
        'description':
            'Complete logistics solutions from pickup to delivery. One-stop solution for all your transport needs.',
        'icon': Icons.local_shipping,
        'color': Colors.amber,
        'userType': UserType.transporter,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What do you need?',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onBackground,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 16),
        ...services
            .map((service) => SimpleActionCard(
                  title: service['title'] as String,
                  description: service['description'] as String,
                  icon: service['icon'] as IconData,
                  color: service['color'] as Color,
                  onTap: () => _navigateToSearch(
                    service['userType'] as UserType,
                    service['title'] as String,
                  ),
                ))
            .toList(),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Other Options',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onBackground,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 16),
        SimpleActionCard(
          title: 'View All Members',
          description:
              'See everyone in our transport directory. Browse all available services and contacts.',
          icon: Icons.people,
          color: Colors.green,
          onTap: () => _navigateToRoute('/user-database', 'All Members'),
        ),
        SimpleActionCard(
          title: 'Get Help & Support',
          description:
              'Need help using the app? Get assistance, contact support, or report a problem.',
          icon: Icons.support_agent,
          color: Colors.purple,
          onTap: () => _navigateToRoute('/help', 'Help & Support'),
        ),
      ],
    );
  }

  Widget _buildSimpleBottomNav(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSimpleNavItem(
                icon: Icons.person,
                label: 'My Profile',
                onTap: () => _navigateToRoute('/profile', 'Profile'),
                theme: theme,
              ),
              _buildSimpleNavItem(
                icon: Icons.home,
                label: 'Home',
                onTap: () => {},
                isSelected: true,
                theme: theme,
              ),
              _buildSimpleNavItem(
                icon: Icons.settings,
                label: 'Settings',
                onTap: () => _navigateToRoute('/settings', 'Settings'),
                theme: theme,
              ),
              _buildSimpleNavItem(
                icon: Icons.help,
                label: 'Help',
                onTap: () => _navigateToRoute('/help', 'Help'),
                theme: theme,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimpleNavItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required ThemeData theme,
    bool isSelected = false,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
