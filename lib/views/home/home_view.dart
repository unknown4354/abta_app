import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/navigation_service.dart';
import '../../models/user_type.dart';
import '../../widgets/user_friendly_card.dart';
import '../../widgets/help_widgets.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  /// Safe navigation to unified search with user type
  void _navigateToSearch(UserType userType, String logMessage) {
    debugPrint(logMessage);
    try {
      // Use Get.toNamed for more reliable navigation
      Get.toNamed('/search', arguments: {'userType': userType});
    } catch (e) {
      debugPrint('Navigation error: $e');
      // Fallback navigation
      try {
        final navigationService = Get.find<NavigationService>();
        navigationService.toUnifiedSearch(arguments: {'userType': userType});
      } catch (fallbackError) {
        debugPrint('Fallback navigation error: $fallbackError');
      }
    }
  }

  /// Safe navigation for bottom nav
  void _navigateToRoute(Future<dynamic> Function() navigationFunction) {
    try {
      navigationFunction();
    } catch (e) {
      debugPrint('Navigation error: $e');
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
            _buildHeader(context, theme),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome section
                    _buildWelcomeSection(theme),

                    const SizedBox(height: 24),

                    // Enhanced help tip with better visibility
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color:
                            theme.colorScheme.primaryContainer.withOpacity(0.3),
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
                                  'how_to_use_app'.tr,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'app_usage_instructions'.tr,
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
                    ),

                    const SizedBox(height: 24),

                    // Role Selection Cards
                    _buildRoleCards(context, theme),

                    const SizedBox(height: 24),

                    // Quick Actions
                    _buildQuickActions(context, theme),

                    const SizedBox(height: 100), // Space for bottom nav
                  ],
                ),
              ),
            ),

            // Bottom Navigation
            _buildBottomNavBar(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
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
          // App Logo/Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'abta_directory'.tr,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  'transport_association'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // User Database Button
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(
                Icons.people,
                color: theme.colorScheme.primary,
              ),
              onPressed: () => Get.toNamed('/user-database'),
              tooltip: 'view_all_members'.tr,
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
          'welcome_greeting'.tr,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onBackground,
            fontSize: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'find_transport_service_tagline'.tr,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'app_description'.tr,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCards(BuildContext context, ThemeData theme) {
    final roles = [
      {
        'title': 'find_truck_drivers',
        'subtitle': 'professional_drivers_for_hire',
        'description': 'truck_drivers_description',
        'icon': Icons.person,
        'color': Colors.orange,
        'userType': UserType.driver,
      },
      {
        'title': 'find_fleet_owners',
        'subtitle': 'companies_with_multiple_trucks',
        'description': 'fleet_owners_description',
        'icon': Icons.business,
        'color': Colors.blue,
        'userType': UserType.fleetOwner,
      },
      {
        'title': 'find_brokers',
        'subtitle': 'transport_intermediaries',
        'description': 'brokers_description',
        'icon': Icons.handshake,
        'color': Colors.teal,
        'userType': UserType.broker,
      },
      {
        'title': 'find_transporters',
        'subtitle': 'complete_transport_solutions',
        'description': 'transporters_description',
        'icon': Icons.local_shipping,
        'color': Colors.amber,
        'userType': UserType.transporter,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'what_do_you_need'.tr,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onBackground,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 16),
        ...roles
            .map((role) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: UserFriendlyCard(
                    title: (role['title'] as String).tr,
                    subtitle: (role['subtitle'] as String).tr,
                    description: (role['description'] as String).tr,
                    icon: role['icon'] as IconData,
                    iconColor: role['color'] as Color,
                    onTap: () => _navigateToSearch(
                      role['userType'] as UserType,
                      '${(role['title'] as String).tr} card tapped - navigating to unified search',
                    ),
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
          'other_options'.tr,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onBackground,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 16),
        ActionCard(
          title: 'view_all_members'.tr,
          subtitle: 'browse_complete_directory'.tr,
          icon: Icons.people,
          onTap: () => Get.toNamed('/user-database'),
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'get_help'.tr,
          subtitle: 'need_assistance_using_app'.tr,
          icon: Icons.help,
          iconColor: Colors.green,
          onTap: () => _navigateToRoute(() => NavigationService.to.toHelp()),
        ),
      ],
    );
  }

  Widget _buildBottomNavBar(ThemeData theme) {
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
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(
                theme,
                Icons.person,
                'profile'.tr,
                () => _navigateToRoute(() => NavigationService.to.toProfile()),
              ),
              _buildNavItem(
                theme,
                Icons.home,
                'home'.tr,
                () => debugPrint('Already on Home'),
                isSelected: true,
              ),
              _buildNavItem(
                theme,
                Icons.settings,
                'settings'.tr,
                () => _navigateToRoute(() => NavigationService.to.toSettings()),
              ),
              _buildNavItem(
                theme,
                Icons.help,
                'help'.tr,
                () => _navigateToRoute(() => NavigationService.to.toHelp()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    ThemeData theme,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isSelected = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primaryContainer.withOpacity(0.6)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
