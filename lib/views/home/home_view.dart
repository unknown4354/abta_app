import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/navigation_service.dart';
import '../../routes/app_routes.dart';
import '../../models/user_type.dart';

class HomeView extends StatelessWidget {
  const HomeView({Key? key}) : super(key: key);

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
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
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
                    onTap: () {
                      print(
                          'Truck Drivers tile tapped - navigating to unified search');
                      try {
                        NavigationService.to.toUnifiedSearch(
                            arguments: {'userType': UserType.truckOwner});
                      } catch (e) {
                        print('Navigation error: $e');
                      }
                    },
                  ),
                  _buildRoleCard(
                    title: 'Fleet Owners',
                    icon: Icons.business,
                    backgroundColor: const Color(0xFFE3F2FD),
                    iconColor: Colors.blue,
                    onTap: () {
                      print(
                          'Fleet Owners tile tapped - navigating to unified search');
                      try {
                        NavigationService.to.toUnifiedSearch(
                            arguments: {'userType': UserType.fleetOwner});
                      } catch (e) {
                        print('Navigation error: $e');
                      }
                    },
                  ),
                  _buildRoleCard(
                    title: 'Brokers',
                    icon: Icons.badge,
                    backgroundColor: const Color(0xFFE0F2F1),
                    iconColor: Colors.teal,
                    onTap: () {
                      print(
                          'Brokers tile tapped - navigating to unified search');
                      try {
                        NavigationService.to.toUnifiedSearch(
                            arguments: {'userType': UserType.broker});
                      } catch (e) {
                        print('Navigation error: $e');
                      }
                    },
                  ),
                  _buildRoleCard(
                    title: 'Transporters',
                    icon: Icons.local_shipping,
                    backgroundColor: const Color(0xFFFFFDE7),
                    iconColor: Colors.amber,
                    onTap: () {
                      print(
                          'Transporters tile tapped - navigating to unified search');
                      try {
                        NavigationService.to.toUnifiedSearch(
                            arguments: {'userType': UserType.transporter});
                      } catch (e) {
                        print('Navigation error: $e');
                      }
                    },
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
              onTap: () => NavigationService.to.toProfile(),
            ),
            _buildNavItem(
              icon: Icons.menu_book_outlined,
              label: 'Directory',
              onTap: () => NavigationService.to.toDirectory(),
              isSelected: true,
            ),
            _buildNavItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              onTap: () => NavigationService.to.toSettings(),
            ),
            _buildNavItem(
              icon: Icons.help_outline,
              label: 'Help',
              onTap: () => NavigationService.to.toHelp(),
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
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? Colors.blue : Colors.grey,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.blue : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
