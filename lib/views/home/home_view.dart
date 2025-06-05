import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/navigation_service.dart';
import '../../models/user_type.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ABTA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              // Navigate to user database
              Get.toNamed('/user-database');
            },
            tooltip: 'User Database',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildRoleCard(
                    title: 'Truck Drivers',
                    icon: Icons.engineering,
                    backgroundColor: const Color(0xFFFFF3E0),
                    iconColor: Colors.orange,
                    onTap: () => _navigateToSearch(UserType.truckOwner,
                        'Truck Drivers tile tapped - navigating to unified search'),
                  ),
                  _buildRoleCard(
                    title: 'Fleet Owners',
                    icon: Icons.business,
                    backgroundColor: const Color(0xFFE3F2FD),
                    iconColor: Colors.blue,
                    onTap: () => _navigateToSearch(UserType.fleetOwner,
                        'Fleet Owners tile tapped - navigating to unified search'),
                  ),
                  _buildRoleCard(
                    title: 'Brokers',
                    icon: Icons.badge,
                    backgroundColor: const Color(0xFFE0F2F1),
                    iconColor: Colors.teal,
                    onTap: () => _navigateToSearch(UserType.broker,
                        'Brokers tile tapped - navigating to unified search'),
                  ),
                  _buildRoleCard(
                    title: 'Transporters',
                    icon: Icons.local_shipping,
                    backgroundColor: const Color(0xFFFFFDE7),
                    iconColor: Colors.amber,
                    onTap: () => _navigateToSearch(UserType.transporter,
                        'Transporters tile tapped - navigating to unified search'),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomNavBar(),
        ],
      ),
    );
  }

  Widget _buildRoleCard({
    required String title,
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 32,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem(
              icon: Icons.person_outline,
              label: 'Profile',
              onTap: () =>
                  _navigateToRoute(() => NavigationService.to.toProfile()),
            ),
            _buildNavItem(
              icon: Icons.menu_book_outlined,
              label: 'Directory',
              onTap: () =>
                  _navigateToRoute(() => NavigationService.to.toDirectory()),
              isSelected: true,
            ),
            _buildNavItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () =>
                  _navigateToRoute(() => NavigationService.to.toSettings()),
            ),
            _buildNavItem(
              icon: Icons.help_outline,
              label: 'Help',
              onTap: () =>
                  _navigateToRoute(() => NavigationService.to.toHelp()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? Colors.orange : Colors.grey,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.orange : Colors.grey,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
