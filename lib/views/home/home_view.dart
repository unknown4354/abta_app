import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/navigation_service.dart';
import '../../models/user_type.dart';
import '../../widgets/user_friendly_card.dart';
import '../../utils/responsive_utils.dart';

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
      // Use Get.toNamed for more reliable navigation with auto-load enabled
      Get.toNamed(
        '/search',
        arguments: {
          'userType': userType,
          'fromHome': true, // Enable auto-loading for home tile navigation
        },
      );
    } catch (e) {
      debugPrint('Navigation error: $e');
      // Fallback navigation
      try {
        final navigationService = Get.find<NavigationService>();
        navigationService.toUnifiedSearch(
          arguments: {
            'userType': userType,
            'fromHome': true, // Enable auto-loading for home tile navigation
          },
        );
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
            Expanded(
              child: SingleChildScrollView(
                padding: context.responsivePadding(
                  mobile: 16,
                  tablet: 20,
                  desktop: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome section
                    _buildWelcomeSection(theme),

                    SizedBox(
                      height: context.responsiveSpacing(
                        mobile: 20,
                        tablet: 24,
                        desktop: 32,
                      ),
                    ),

                    // How to use guide
                    _buildUsageGuide(theme),

                    SizedBox(
                      height: context.responsiveSpacing(
                        mobile: 20,
                        tablet: 24,
                        desktop: 32,
                      ),
                    ),

                    // Service tiles
                    _buildServiceTiles(context, theme),

                    SizedBox(
                      height: context.responsiveSpacing(
                        mobile: 80,
                        tablet: 100,
                        desktop: 120,
                      ),
                    ), // Space for bottom nav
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

  Widget _buildWelcomeSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              children: [
                Text(
                  '👋 ',
                  style: TextStyle(fontSize: context.responsiveFontSize(32)),
                ),
                Expanded(
                  child: Text(
                    'welcome'.tr,
                    style: context.responsiveTextStyle(
                      theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onBackground,
                        fontSize: context.responsiveFontSize(28),
                      ),
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: context.responsiveSpacing()),
        Text(
          'Find reliable transport services in your area',
          style: context.responsiveTextStyle(
            theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onBackground,
            ),
          ),
          overflow: TextOverflow.visible,
          softWrap: true,
        ),
      ],
    );
  }

  Widget _buildUsageGuide(ThemeData theme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          padding: context.responsivePadding(
            mobile: 16,
            tablet: 20,
            desktop: 24,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: context.responsiveBorderRadius(),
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
                size: context.responsiveIconSize(28),
              ),
              SizedBox(width: context.responsiveSpacing()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to Use App',
                      style: context.responsiveTextStyle(
                        theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: context.responsiveSpacing(
                        mobile: 4,
                        tablet: 6,
                        desktop: 8,
                      ),
                    ),
                    Text(
                      'Choose your service type from the menu below to find verified professionals in your area',
                      style: context.responsiveTextStyle(
                        theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      overflow: TextOverflow.visible,
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildServiceTiles(BuildContext context, ThemeData theme) {
    final services = [
      {
        'title': 'find_truck_drivers',
        'subtitle': 'professional_drivers_for_hire',
        'icon': Icons.person,
        'color': const Color(0xFFEA580C),
        'userType': UserType.driver,
      },
      {
        'title': 'find_fleet_owners',
        'subtitle': 'companies_with_multiple_trucks',
        'icon': Icons.business,
        'color': const Color(0xFF2563EB),
        'userType': UserType.fleetOwner,
      },
      {
        'title': 'find_brokers',
        'subtitle': 'transport_intermediaries',
        'icon': Icons.handshake,
        'color': const Color(0xFF0D9488),
        'userType': UserType.broker,
      },
      {
        'title': 'find_transporters',
        'subtitle': 'complete_transport_solutions',
        'icon': Icons.local_shipping,
        'color': const Color(0xFF7C3AED),
        'userType': UserType.transporter,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What do you need?',
          style: context.responsiveTextStyle(
            theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onBackground,
              fontSize: context.responsiveFontSize(22),
            ),
          ),
        ),
        SizedBox(height: context.responsiveSpacing()),
        ...services
            .map(
              (service) => Padding(
                padding: EdgeInsets.only(bottom: context.responsiveSpacing()),
                child: _buildServiceCard(
                  context: context,
                  theme: theme,
                  title: (service['title'] as String).tr,
                  subtitle: (service['subtitle'] as String).tr,
                  icon: service['icon'] as IconData,
                  iconColor: service['color'] as Color,
                  onTap: () => _navigateToSearch(
                    service['userType'] as UserType,
                    '${(service['title'] as String).tr} card tapped',
                  ),
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  Widget _buildServiceCard({
    required BuildContext context,
    required ThemeData theme,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: ResponsiveUtils.getResponsiveElevation(context),
      shape: RoundedRectangleBorder(
        borderRadius: context.responsiveBorderRadius(),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: context.responsiveBorderRadius(),
        child: Container(
          constraints: BoxConstraints(
            minHeight: context.responsiveButtonHeight(
              mobile: 80,
              tablet: 90,
              desktop: 100,
            ),
          ),
          padding: context.responsivePadding(
            mobile: 16,
            tablet: 20,
            desktop: 24,
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(
                  context.responsiveSpacing(
                    mobile: 10,
                    tablet: 12,
                    desktop: 14,
                  ),
                ),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: context.responsiveBorderRadius(
                    mobile: 10,
                    tablet: 12,
                    desktop: 14,
                  ),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: context.responsiveIconSize(28),
                ),
              ),
              SizedBox(width: context.responsiveSpacing()),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: context.responsiveTextStyle(
                        theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                    SizedBox(
                      height: context.responsiveSpacing(
                        mobile: 2,
                        tablet: 4,
                        desktop: 6,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: context.responsiveTextStyle(
                        theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: context.responsiveSpacing(
                  mobile: 8,
                  tablet: 12,
                  desktop: 16,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: theme.colorScheme.onSurfaceVariant,
                size: context.responsiveIconSize(16),
              ),
            ],
          ),
        ),
      ),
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
