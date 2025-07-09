import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/user_database_service.dart';
import '../../widgets/user_database_tile.dart';
import '../../models/user_type.dart';
import '../../controllers/theme_service.dart';
import '../../utils/security_utils.dart';

class UserDatabaseView extends StatefulWidget {
  const UserDatabaseView({Key? key}) : super(key: key);

  @override
  State<UserDatabaseView> createState() => _UserDatabaseViewState();
}

class _UserDatabaseViewState extends State<UserDatabaseView> {
  UserDatabaseService? _userDatabaseService;

  UserDatabaseService get userDatabaseService {
    _userDatabaseService ??= Get.find<UserDatabaseService>();
    return _userDatabaseService!;
  }

  final TextEditingController _searchController = TextEditingController();

  final RxList<Map<String, dynamic>> _users = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _filteredUsers =
      <Map<String, dynamic>>[].obs;
  final RxBool _isLoading = false.obs;
  final Rx<UserType?> _selectedUserType = Rx<UserType?>(null);
  final RxString _searchQuery = ''.obs;

  @override
  void initState() {
    super.initState();
    _loadUsers();

    // Listen to search query changes
    _searchController.addListener(() {
      _searchQuery.value = _searchController.text;
      _filterUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    _isLoading.value = true;
    try {
      final users = await userDatabaseService.getAllUsers();
      final transformedUsers = users.map((userData) {
        return userDatabaseService.transformUserForDisplay(userData);
      }).toList();

      _users.assignAll(transformedUsers);
      _filterUsers();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load users: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  void _filterUsers() {
    List<Map<String, dynamic>> filtered = List.from(_users);

    // Filter by user type
    if (_selectedUserType.value != null) {
      filtered = filtered.where((user) {
        return user['userType'] == _selectedUserType.value.toString();
      }).toList();
    }

    // Filter by search query
    if (_searchQuery.value.isNotEmpty) {
      final query = _searchQuery.value.toLowerCase();
      filtered = filtered.where((user) {
        final name = (user['name'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        final phone = (user['phone'] ?? '').toString().toLowerCase();
        final location = (user['location'] ?? '').toString().toLowerCase();

        return name.contains(query) ||
            email.contains(query) ||
            phone.contains(query) ||
            location.contains(query);
      }).toList();
    }

    _filteredUsers.assignAll(filtered);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Database',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: ThemeService.cardColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: ThemeService.backgroundColor,
      body: Column(
        children: [
          // Search and Filter Header
          Container(
            padding: const EdgeInsets.all(16),
            color: ThemeService.cardColor,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: ThemeService.isDarkMode
                        ? Colors.grey[800]
                        : Colors.grey[100],
                  ),
                ),

                const SizedBox(height: 12),

                // User Type Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', null),
                      const SizedBox(width: 8),
                      ...UserType.values.map(
                        (type) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _buildFilterChip(type.displayName, type),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Results Count
          Obx(() => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: ThemeService.backgroundColor,
                child: Row(
                  children: [
                    Text(
                      '${_filteredUsers.length} user${_filteredUsers.length != 1 ? 's' : ''} found',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (_isLoading.value)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              )),

          // User List
          Expanded(
            child: Obx(() {
              if (_isLoading.value && _users.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (_filteredUsers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _users.isEmpty
                            ? 'No users found in database'
                            : 'No users match your search',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (_users.isEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Users will appear here when they register',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _loadUsers,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: _filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    return UserDatabaseTile(
                      userData: user,
                      onTap: () => _showUserDetails(user),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, UserType? userType) {
    return Obx(() {
      final isSelected = _selectedUserType.value == userType;
      return FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : null,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          _selectedUserType.value = selected ? userType : null;
          _filterUsers();
        },
        selectedColor: _getUserTypeColor(userType),
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected
                ? _getUserTypeColor(userType)
                : Colors.grey.withValues(alpha: 0.5),
          ),
        ),
      );
    });
  }

  Color _getUserTypeColor(UserType? userType) {
    switch (userType) {
      case UserType.driver:
        return const Color(0xFFEA580C);
      case UserType.fleetOwner:
        return Colors.blue;
      case UserType.broker:
        return Colors.teal;
      case UserType.transporter:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _showUserDetails(Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  _getUserTypeIcon(user['userTypeDisplay'] ?? ''),
                  size: 32,
                  color: _getUserTypeColor(_parseUserType(user['userType'])),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'] ?? 'Unknown User',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user['userTypeDisplay'] ?? 'Unknown Type',
                        style: TextStyle(
                          fontSize: 16,
                          color: _getUserTypeColor(
                              _parseUserType(user['userType'])),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (user['verified'] == true)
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
                        Icon(Icons.verified, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Verified',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Contact Information
            _buildDetailSection('Contact Information', [
              if (user['phone'] != null && user['phone'].toString().isNotEmpty)
                _buildDetailRow(Icons.phone, 'Phone', user['phone'].toString()),
              if (user['email'] != null && user['email'].toString().isNotEmpty)
                _buildDetailRow(Icons.email, 'Email', user['email'].toString()),
              if (user['location'] != null &&
                  user['location'].toString().isNotEmpty)
                _buildDetailRow(
                    Icons.location_on, 'Location', user['location'].toString()),
            ]),

            const SizedBox(height: 16),

            // User Type Specific Information
            _buildUserTypeSpecificDetails(user),

            const SizedBox(height: 16),

            // Additional Information
            _buildDetailSection('Additional Information', [
              if (user['rating'] != null)
                _buildDetailRow(
                    Icons.star, 'Rating', '${user['rating']} / 5.0'),
              if (user['joinedDate'] != null)
                _buildDetailRow(Icons.calendar_today, 'Joined',
                    _formatDate(user['joinedDate'])),
              if (user['lastActive'] != null)
                _buildDetailRow(Icons.access_time, 'Last Active',
                    _formatDate(user['lastActive'])),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeSpecificDetails(Map<String, dynamic> user) {
    final userTypeDisplay = user['userTypeDisplay'] ?? '';
    List<Widget> details = [];

    switch (userTypeDisplay) {
      case 'Truck Owner':
        if (user['vehicleType'] != null &&
            user['vehicleType'] != 'Not specified')
          details.add(_buildDetailRow(
              Icons.local_shipping, 'Vehicle Type', user['vehicleType']));
        if (user['licenseNumber'] != null &&
            user['licenseNumber'] != 'Not provided')
          details.add(_buildDetailRow(Icons.card_membership, 'License',
              SecurityUtils.maskIdNumber(user['licenseNumber'])));
        if (user['vehicleRegistration'] != null &&
            user['vehicleRegistration'] != 'Not provided')
          details.add(_buildDetailRow(Icons.confirmation_number, 'Registration',
              user['vehicleRegistration']));
        break;

      case 'Fleet Owner':
        if (user['companyName'] != null &&
            user['companyName'] != 'Not specified')
          details.add(
              _buildDetailRow(Icons.business, 'Company', user['companyName']));
        if (user['fleetSize'] != null && user['fleetSize'] != '0')
          details.add(_buildDetailRow(
              Icons.directions_car, 'Fleet Size', user['fleetSize']));
        if (user['businessRegistration'] != null &&
            user['businessRegistration'] != 'Not provided')
          details.add(_buildDetailRow(Icons.business_center, 'Business Reg.',
              user['businessRegistration']));
        break;

      case 'Broker':
        if (user['experience'] != null && user['experience'] != '0')
          details.add(_buildDetailRow(
              Icons.work, 'Experience', '${user['experience']} years'));
        if (user['operatingAreas'] != null &&
            user['operatingAreas'] != 'Not specified')
          details.add(_buildDetailRow(
              Icons.map, 'Operating Areas', user['operatingAreas']));
        if (user['brokerLicense'] != null &&
            user['brokerLicense'] != 'Not provided')
          details.add(_buildDetailRow(
              Icons.badge, 'Broker License', user['brokerLicense']));
        break;

      case 'Transporter':
        if (user['companyName'] != null &&
            user['companyName'] != 'Not specified')
          details.add(
              _buildDetailRow(Icons.business, 'Company', user['companyName']));
        if (user['serviceAreas'] != null &&
            user['serviceAreas'] != 'Not specified')
          details.add(_buildDetailRow(
              Icons.room_service, 'Service Areas', user['serviceAreas']));
        if (user['transportLicense'] != null &&
            user['transportLicense'] != 'Not provided')
          details.add(_buildDetailRow(Icons.local_shipping, 'Transport License',
              user['transportLicense']));
        break;
    }

    if (details.isEmpty) return const SizedBox.shrink();

    return _buildDetailSection('$userTypeDisplay Details', details);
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

  UserType? _parseUserType(dynamic userType) {
    if (userType == null) return null;
    final userTypeString = userType.toString();
    try {
      return UserType.values.firstWhere(
        (type) => type.toString() == userTypeString,
      );
    } catch (e) {
      return null;
    }
  }

  String _formatDate(dynamic date) {
    try {
      if (date == null) return 'N/A';

      DateTime dateTime;
      if (date is DateTime) {
        dateTime = date;
      } else if (date is String) {
        dateTime = DateTime.parse(date);
      } else {
        return 'N/A';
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
      return 'N/A';
    }
  }
}
