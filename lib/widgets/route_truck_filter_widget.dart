import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/india_cities.dart';
import '../models/user_type.dart';
import '../services/search_filter_service.dart';
import '../controllers/theme_service.dart';
import 'searchable_dropdown.dart';

class RouteTruckFilterWidget extends StatefulWidget {
  final EdgeInsets? padding;
  final Function(Map<String, dynamic>)? onFiltersChanged;
  final UserType? userType;

  const RouteTruckFilterWidget({
    Key? key,
    this.padding,
    this.onFiltersChanged,
    this.userType,
  }) : super(key: key);

  @override
  State<RouteTruckFilterWidget> createState() => _RouteTruckFilterWidgetState();
}

class _RouteTruckFilterWidgetState extends State<RouteTruckFilterWidget> {
  final SearchFilterService _filterService = Get.find<SearchFilterService>();

  // Route-based filters (for non-driver user types)
  String? selectedFromCity;
  String? selectedToCity;

  // Driver-specific filters
  String? aadharNumber;
  String? drivingLicenseNumber;

  // Common filters
  List<String> selectedTruckTypes = [];
  String? customTruckType;
  bool showCustomTruckInput = false;
  bool isExpanded = false; // Track if truck types are expanded

  final TextEditingController customTruckController = TextEditingController();
  final TextEditingController aadharController = TextEditingController();
  final TextEditingController licenseController = TextEditingController();

  // Comprehensive truck types with "Other" option
  static const List<String> truckTypes = [
    // Open Body Trucks
    '17 Feet Open',
    '20 Feet Open',
    '22 Feet Open',
    '24 Feet Open',
    '10 Whl Open',
    '12 Whl Open',
    '14 Whl Open',
    '16 Whl Open',
    '18 Whl Open',

    // Closed Body Trucks
    '20 Feet Closed',
    '22 Feet Closed',
    '24 Feet Closed',
    '32 Feet Single Axle',
    '32 Feet Single Axle High Cube',
    '32 Feet Multi Axle',
    '32 Feet Multi Axle High Cube',
    '32 Feet Triple Axle',

    // Special Vehicles
    '40ft Trailer',
    '32ft Platform (SXL)',
    'Trala - 30MT',
    'Trala - 35MT',
    'Trala - 42MT',

    // Traditional Categories
    'Tipper',
    'Container',
    'Tanker',

    // Other option
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentFilters();
  }

  @override
  void dispose() {
    customTruckController.dispose();
    aadharController.dispose();
    licenseController.dispose();
    super.dispose();
  }

  void _loadCurrentFilters() {
    // Load current filters from the service
    if (widget.userType == UserType.driver) {
      // Load driver-specific filters
      aadharNumber = _filterService.activeFilters['aadharNumber'] as String?;
      drivingLicenseNumber =
          _filterService.activeFilters['drivingLicenseNumber'] as String?;

      if (aadharNumber != null) {
        aadharController.text = aadharNumber!;
      }
      if (drivingLicenseNumber != null) {
        licenseController.text = drivingLicenseNumber!;
      }
    } else {
      // Load route-based filters for other user types
      selectedFromCity = _filterService.activeFilters['fromCity'] as String?;
      selectedToCity = _filterService.activeFilters['toCity'] as String?;
    }

    final currentTruckTypes =
        _filterService.activeFilters['truckTypes'] as List<String>?;
    if (currentTruckTypes != null) {
      selectedTruckTypes = List<String>.from(currentTruckTypes);
    }

    customTruckType =
        _filterService.activeFilters['customTruckType'] as String?;
    showCustomTruckInput = selectedTruckTypes.contains('Other');

    if (showCustomTruckInput && customTruckType != null) {
      customTruckController.text = customTruckType!;
    }
  }

  void _updateFilters() {
    final Map<String, dynamic> filters = {};

    if (widget.userType == UserType.driver) {
      // Handle driver-specific filters
      if (aadharNumber != null && aadharNumber!.isNotEmpty) {
        filters['aadharNumber'] = aadharNumber;
      }

      if (drivingLicenseNumber != null && drivingLicenseNumber!.isNotEmpty) {
        filters['drivingLicenseNumber'] = drivingLicenseNumber;
      }

      // Update the search filter service for driver filters
      _filterService.setFilter('aadharNumber',
          aadharNumber?.isNotEmpty == true ? aadharNumber : null);
      _filterService.setFilter(
          'drivingLicenseNumber',
          drivingLicenseNumber?.isNotEmpty == true
              ? drivingLicenseNumber
              : null);
    } else {
      // Handle route-based filters for other user types
      if (selectedFromCity != null) {
        filters['fromCity'] = selectedFromCity;
      }

      if (selectedToCity != null) {
        filters['toCity'] = selectedToCity;
      }

      // Update the search filter service for route filters
      _filterService.setFilter('fromCity', selectedFromCity);
      _filterService.setFilter('toCity', selectedToCity);
    }

    if (selectedTruckTypes.isNotEmpty) {
      filters['truckTypes'] = selectedTruckTypes;
    }

    if (showCustomTruckInput &&
        customTruckType != null &&
        customTruckType!.isNotEmpty) {
      filters['customTruckType'] = customTruckType;
    }

    // Update the search filter service for common filters
    _filterService.setFilter(
        'truckTypes', selectedTruckTypes.isEmpty ? null : selectedTruckTypes);
    _filterService.setFilter('customTruckType', customTruckType);

    // Notify parent widget
    widget.onFiltersChanged?.call(filters);
  }

  // Get truck types to display based on expansion state
  List<String> _getTruckTypesToDisplay() {
    const int initialDisplayCount = 6;

    if (isExpanded) {
      return List.from(truckTypes);
    } else {
      return truckTypes.take(initialDisplayCount).toList();
    }
  }

  // Check if there are more truck types to show
  bool _hasMoreTruckTypes() {
    const int initialDisplayCount = 6;
    return truckTypes.length > initialDisplayCount;
  }

  // Build driver-specific text field
  Widget _buildDriverTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required Widget prefixIcon,
    int? maxLength,
    TextInputType? keyboardType,
    required Function(String) onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: ThemeService.isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: ThemeService.isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: ThemeService.primaryColor,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: ThemeService.isDarkMode ? Colors.grey[850] : Colors.grey[50],
        counterText: maxLength != null ? null : '',
        labelStyle: TextStyle(
          color: ThemeService.isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
        hintStyle: TextStyle(
          color: ThemeService.isDarkMode ? Colors.grey[500] : Colors.grey[500],
        ),
      ),
      style: TextStyle(
        color: ThemeService.textColor,
      ),
      onChanged: onChanged,
    );
  }

  // Generate comprehensive list of Indian cities with pincodes for better searchability
  List<String> get _citiesWithPincodes {
    final cities = IndiaCities.allCities;
    final List<String> citiesWithPincodes = [];

    // Add original cities
    citiesWithPincodes.addAll(cities);

    // Add some major cities with common pincodes for better searchability
    citiesWithPincodes.addAll([
      'Mumbai - 400001',
      'Mumbai - 400002',
      'Mumbai - 400003',
      'Mumbai - 400004',
      'Mumbai - 400005',
      'Delhi - 110001',
      'Delhi - 110002',
      'Delhi - 110003',
      'Delhi - 110004',
      'Delhi - 110005',
      'Bengaluru - 560001',
      'Bengaluru - 560002',
      'Bengaluru - 560003',
      'Bengaluru - 560004',
      'Bengaluru - 560005',
      'Chennai - 600001',
      'Chennai - 600002',
      'Chennai - 600003',
      'Chennai - 600004',
      'Chennai - 600005',
      'Pune - 411001',
      'Pune - 411002',
      'Pune - 411003',
      'Pune - 411004',
      'Pune - 411005',
      'Hyderabad - 500001',
      'Hyderabad - 500002',
      'Hyderabad - 500003',
      'Hyderabad - 500004',
      'Hyderabad - 500005',
      'Kolkata - 700001',
      'Kolkata - 700002',
      'Kolkata - 700003',
      'Kolkata - 700004',
      'Kolkata - 700005',
      'Ahmedabad - 380001',
      'Ahmedabad - 380002',
      'Ahmedabad - 380003',
      'Ahmedabad - 380004',
      'Ahmedabad - 380005',
    ]);

    return citiesWithPincodes;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.padding ?? const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Conditional Section based on user type
          if (widget.userType == UserType.driver) ...[
            // Driver-specific filters: Aadhar and License
            _buildSectionHeader('Driver Verification', Icons.verified_user),
            const SizedBox(height: 8),

            // Aadhar and License Number fields
            LayoutBuilder(
              builder: (context, constraints) {
                // Use column layout on smaller screens to prevent overflow
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [
                      _buildDriverTextField(
                        controller: aadharController,
                        labelText: 'Aadhar Number',
                        hintText: 'Enter full 12-digit Aadhar number',
                        prefixIcon:
                            const Icon(Icons.credit_card, color: Colors.blue),
                        maxLength: 12,
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          setState(() {
                            aadharNumber = value;
                          });
                          _updateFilters();
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildDriverTextField(
                        controller: licenseController,
                        labelText: 'Driving License Number',
                        hintText: 'Enter full driving license number',
                        prefixIcon: const Icon(Icons.card_membership,
                            color: Colors.orange),
                        onChanged: (value) {
                          setState(() {
                            drivingLicenseNumber = value;
                          });
                          _updateFilters();
                        },
                      ),
                    ],
                  );
                } else {
                  // Use row layout on larger screens
                  return Row(
                    children: [
                      Expanded(
                        child: _buildDriverTextField(
                          controller: aadharController,
                          labelText: 'Aadhar Number',
                          hintText: 'Enter full 12-digit Aadhar number',
                          prefixIcon:
                              const Icon(Icons.credit_card, color: Colors.blue),
                          maxLength: 12,
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            setState(() {
                              aadharNumber = value;
                            });
                            _updateFilters();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDriverTextField(
                          controller: licenseController,
                          labelText: 'Driving License Number',
                          hintText: 'Enter full driving license number',
                          prefixIcon: const Icon(Icons.card_membership,
                              color: Colors.orange),
                          onChanged: (value) {
                            setState(() {
                              drivingLicenseNumber = value;
                            });
                            _updateFilters();
                          },
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ] else ...[
            // Route Selection Section for other user types
            _buildSectionHeader('Route Selection', Icons.route),
            const SizedBox(height: 8),

            // From and To City Dropdowns
            LayoutBuilder(
              builder: (context, constraints) {
                // Use column layout on smaller screens to prevent overflow
                if (constraints.maxWidth < 600) {
                  return Column(
                    children: [
                      SearchableDropdown(
                        items: _citiesWithPincodes,
                        value: selectedFromCity,
                        labelText: 'From City',
                        hintText: 'Search city/pincode',
                        prefixIcon:
                            const Icon(Icons.location_on, color: Colors.green),
                        onChanged: (value) {
                          setState(() {
                            selectedFromCity = value;
                            // Clear "To" city if it's the same as "From" city
                            if (selectedToCity == value) {
                              selectedToCity = null;
                            }
                          });
                          _updateFilters();
                        },
                      ),
                      const SizedBox(height: 12),
                      SearchableDropdown(
                        items: _citiesWithPincodes
                            .where((city) => city != selectedFromCity)
                            .toList(),
                        value: selectedToCity,
                        labelText: 'To City',
                        hintText: 'Search city/pincode',
                        prefixIcon: const Icon(Icons.location_on_outlined,
                            color: Colors.red),
                        onChanged: (value) {
                          setState(() {
                            selectedToCity = value;
                          });
                          _updateFilters();
                        },
                      ),
                    ],
                  );
                } else {
                  // Use row layout on larger screens
                  return Row(
                    children: [
                      Expanded(
                        child: SearchableDropdown(
                          items: _citiesWithPincodes,
                          value: selectedFromCity,
                          labelText: 'From City',
                          hintText: 'Search city/pincode',
                          prefixIcon: const Icon(Icons.location_on,
                              color: Colors.green),
                          onChanged: (value) {
                            setState(() {
                              selectedFromCity = value;
                              // Clear "To" city if it's the same as "From" city
                              if (selectedToCity == value) {
                                selectedToCity = null;
                              }
                            });
                            _updateFilters();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SearchableDropdown(
                          items: _citiesWithPincodes
                              .where((city) => city != selectedFromCity)
                              .toList(),
                          value: selectedToCity,
                          labelText: 'To City',
                          hintText: 'Search city/pincode',
                          prefixIcon: const Icon(Icons.location_on_outlined,
                              color: Colors.red),
                          onChanged: (value) {
                            setState(() {
                              selectedToCity = value;
                            });
                            _updateFilters();
                          },
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ],

          const SizedBox(height: 16),

          // Truck Types Section
          _buildSectionHeader('Truck Types', FontAwesomeIcons.truck),
          const SizedBox(height: 8),

          // Truck Type Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._getTruckTypesToDisplay().map((truckType) {
                final isSelected = selectedTruckTypes.contains(truckType);
                final isOther = truckType == 'Other';

                return FilterChip(
                  label: Text(
                    truckType,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected
                          ? Colors.white
                          : ThemeService.isDarkMode
                              ? Colors.grey[300]
                              : Colors.grey[700],
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedTruckTypes.add(truckType);
                        if (isOther) {
                          showCustomTruckInput = true;
                        }
                      } else {
                        selectedTruckTypes.remove(truckType);
                        if (isOther) {
                          showCustomTruckInput = false;
                          customTruckType = null;
                          customTruckController.clear();
                        }
                      }
                    });
                    _updateFilters();
                  },
                  backgroundColor: ThemeService.isDarkMode
                      ? Colors.grey[800]
                      : Colors.grey[100],
                  selectedColor: ThemeService.primaryColor,
                  checkmarkColor: Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? ThemeService.primaryColor
                        : ThemeService.isDarkMode
                            ? Colors.grey[600]!
                            : Colors.grey[300]!,
                    width: 1,
                  ),
                  elevation: isSelected ? 2 : 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                );
              }).toList(),

              // Show More/Show Less button
              if (_hasMoreTruckTypes())
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: ThemeService.isDarkMode
                          ? Colors.grey[700]
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ThemeService.isDarkMode
                            ? Colors.grey[600]!
                            : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isExpanded ? 'Show Less' : 'Show More',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ThemeService.isDarkMode
                                ? Colors.grey[300]
                                : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                          size: 16,
                          color: ThemeService.isDarkMode
                              ? Colors.grey[300]
                              : Colors.grey[700],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          // Custom Truck Type Input (shown when "Other" is selected)
          if (showCustomTruckInput) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: customTruckController,
              decoration: InputDecoration(
                labelText: 'Specify Truck Type',
                hintText: 'Enter the specific truck type you need',
                prefixIcon: const Icon(FontAwesomeIcons.truck, size: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: ThemeService.isDarkMode
                    ? Colors.grey[800]
                    : Colors.grey[50],
              ),
              style: TextStyle(
                color: ThemeService.isDarkMode ? Colors.white : Colors.black87,
              ),
              onChanged: (value) {
                setState(() {
                  customTruckType = value.trim().isEmpty ? null : value.trim();
                });
                _updateFilters();
              },
            ),
          ],

          const SizedBox(height: 16),

          // Clear Filters Button
          if (selectedFromCity != null ||
              selectedToCity != null ||
              selectedTruckTypes.isNotEmpty) ...[
            Center(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    selectedFromCity = null;
                    selectedToCity = null;
                    selectedTruckTypes.clear();
                    customTruckType = null;
                    showCustomTruckInput = false;
                    customTruckController.clear();
                  });
                  _updateFilters();
                },
                icon: const Icon(Icons.clear, size: 16),
                label: const Text('Clear Filters'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red[600],
                  side: BorderSide(color: Colors.red[300]!),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: ThemeService.primaryColor,
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ThemeService.onSurfaceColor,
          ),
        ),
      ],
    );
  }
}
