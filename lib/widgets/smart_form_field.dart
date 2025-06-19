import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/smart_registration_form_fields.dart';
import '../models/route_entry.dart';
import '../models/india_cities.dart';
import '../services/image_upload_service.dart';
import '../services/route_data_service.dart';
import '../controllers/auth_controller_firebase.dart';
import 'searchable_dropdown.dart';

class SmartFormField extends StatelessWidget {
  final FormFieldConfig config;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Function(dynamic) onChanged;
  final dynamic initialValue;

  const SmartFormField({
    Key? key,
    required this.config,
    this.controller,
    this.focusNode,
    required this.onChanged,
    this.initialValue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    switch (config.type) {
      case FormFieldType.text:
      case FormFieldType.phone:
      case FormFieldType.email:
      case FormFieldType.number:
        return _buildTextFormField(context, primaryColor);
      case FormFieldType.dropdown:
        return _buildDropdownField(context, primaryColor);
      case FormFieldType.multiSelect:
        return _buildMultiSelectField(context, primaryColor);
      case FormFieldType.radio:
        return _buildRadioField(context, primaryColor);
      case FormFieldType.yesNo:
        return _buildYesNoField(context, primaryColor);
      case FormFieldType.address:
        return _buildAddressField(context, primaryColor);
      case FormFieldType.image:
        return _buildImageField(context, primaryColor);
      case FormFieldType.date:
        return _buildDateField(context, primaryColor);
      case FormFieldType.multipleRoutes:
        return _buildMultipleRoutesField(context, primaryColor);
    }
  }

  Widget _buildTextFormField(BuildContext context, Color primaryColor) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: _getKeyboardType(),
      maxLength: config.maxLength,
      readOnly: config.isReadOnly,
      decoration: InputDecoration(
        labelText: config.label,
        hintText: config.hint,
        prefixIcon: Icon(_getIconData(), color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        counterText: '', // Hide character counter
      ),
      validator: (value) {
        if (config.isRequired && (value == null || value.trim().isEmpty)) {
          return 'This field is required';
        }

        if (config.type == FormFieldType.email &&
            value != null &&
            value.isNotEmpty) {
          if (!value.contains('@') || !value.contains('.')) {
            return 'Please enter a valid email address';
          }
        }

        if (config.type == FormFieldType.phone &&
            value != null &&
            value.isNotEmpty) {
          if (value.length != 10 || int.tryParse(value) == null) {
            return 'Please enter a valid 10-digit phone number';
          }
        }

        return null;
      },
      onChanged: (value) => onChanged(value),
    );
  }

  Widget _buildDropdownField(BuildContext context, Color primaryColor) {
    return DropdownButtonFormField<String>(
      value: initialValue as String?,
      decoration: InputDecoration(
        labelText: config.label,
        hintText: config.hint,
        prefixIcon: Icon(_getIconData(), color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
      ),
      items: config.options?.map((String option) {
        return DropdownMenuItem<String>(
          value: option,
          child: Text(option),
        );
      }).toList(),
      onChanged: (value) => onChanged(value),
      validator: (value) {
        if (config.isRequired && (value == null || value.isEmpty)) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  Widget _buildMultiSelectField(BuildContext context, Color primaryColor) {
    final selectedValues = initialValue as List<String>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          config.label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              if (selectedValues.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: selectedValues.map((value) {
                    return Chip(
                      label: Text(value),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        final newList = List<String>.from(selectedValues);
                        newList.remove(value);
                        onChanged(newList);
                      },
                    );
                  }).toList(),
                ),
                const Divider(),
              ],
              ...config.options?.map((option) {
                    final isSelected = selectedValues.contains(option);
                    return CheckboxListTile(
                      title: Text(option),
                      value: isSelected,
                      onChanged: (bool? value) {
                        final newList = List<String>.from(selectedValues);
                        if (value == true) {
                          newList.add(option);
                        } else {
                          newList.remove(option);
                        }
                        onChanged(newList);
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    );
                  }).toList() ??
                  [],
            ],
          ),
        ),
        if (config.isRequired && selectedValues.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Please select at least one option',
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRadioField(BuildContext context, Color primaryColor) {
    final selectedValue = initialValue as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          config.label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: config.options?.map((option) {
                  return RadioListTile<String>(
                    title: Text(option),
                    value: option,
                    groupValue: selectedValue,
                    onChanged: (value) => onChanged(value),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  );
                }).toList() ??
                [],
          ),
        ),
      ],
    );
  }

  Widget _buildYesNoField(BuildContext context, Color primaryColor) {
    final selectedValue = initialValue as bool?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          config.label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Yes'),
                  value: true,
                  groupValue: selectedValue,
                  onChanged: (value) => onChanged(value),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('No'),
                  value: false,
                  groupValue: selectedValue,
                  onChanged: (value) => onChanged(value),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressField(BuildContext context, Color primaryColor) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: config.label,
        hintText: config.hint,
        prefixIcon: Icon(_getIconData(), color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        alignLabelWithHint: true,
      ),
      validator: (value) {
        if (config.isRequired && (value == null || value.trim().isEmpty)) {
          return 'This field is required';
        }
        return null;
      },
      onChanged: (value) => onChanged(value),
    );
  }

  Widget _buildImageField(BuildContext context, Color primaryColor) {
    final imageUploadService = Get.find<ImageUploadService>();
    final authController = Get.find<AuthControllerFirebase>();
    final currentImageUrl = initialValue as String?;
    final hasImage = currentImageUrl != null && currentImageUrl.isNotEmpty;

    // Reset upload state if it's stuck on this field or no field is actively uploading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (imageUploadService.isUploading.value &&
          imageUploadService.currentUploadField.value.isEmpty) {
        imageUploadService.resetUploadState();
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Field label with status
        Row(
          children: [
            Expanded(
              child: Text(
                config.label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
              ),
            ),
            if (hasImage)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Uploaded',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            if (!config.isRequired)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Optional',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Upload status indicator
        Obx(() {
          if (imageUploadService.isFieldUploading(config.key)) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryColor.withOpacity(0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          value: imageUploadService.uploadProgress.value,
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(primaryColor),
                          backgroundColor: Colors.grey.shade300,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Uploading ${config.label.toLowerCase()}...',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: primaryColor,
                          ),
                        ),
                      ),
                      Text(
                        '${(imageUploadService.uploadProgress.value * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: imageUploadService.uploadProgress.value,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    minHeight: 3,
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        }),

        // Image container
        Container(
          height: hasImage
              ? 180
              : 150, // Increased from 120 to 150 to prevent overflow
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(
              color: hasImage
                  ? primaryColor.withOpacity(0.3)
                  : Colors.grey.shade300,
              width: hasImage ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
            color:
                hasImage ? primaryColor.withOpacity(0.02) : Colors.grey.shade50,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                final userId = authController.userData['id'] ??
                    DateTime.now().millisecondsSinceEpoch.toString();

                if (config.key == 'profilePhoto') {
                  // Profile photo upload
                  imageUploadService.showImagePickerOptions(
                    context,
                    onImageSelected: (imageUrl) {
                      onChanged(imageUrl);
                    },
                    userId: userId,
                    documentType: 'profile',
                    showRemoveOption: hasImage,
                  );
                } else {
                  // Document upload
                  imageUploadService.showDocumentPickerOptions(
                    context,
                    onImageSelected: (imageUrl) {
                      onChanged(imageUrl);
                    },
                    userId: userId,
                    documentType: config.key,
                    documentTitle: config.label,
                    showRemoveOption: hasImage,
                    fieldKey: config.key,
                  );
                }
              },
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Stack(
                        children: [
                          // Display uploaded image
                          Image.network(
                            currentImageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                      strokeWidth: 3,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          primaryColor),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Loading image...',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.red.shade50,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      size: 40,
                                      color: Colors.red.shade400,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Failed to load image',
                                      style: TextStyle(
                                        color: Colors.red.shade600,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tap to try again',
                                      style: TextStyle(
                                        color: Colors.red.shade400,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          // Gradient overlay for better text visibility
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(11),
                                  bottomLeft: Radius.circular(20),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                  colors: [
                                    Colors.black.withOpacity(0.6),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Edit icon
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.edit,
                                color: primaryColor,
                                size: 16,
                              ),
                            ),
                          ),

                          // File size indicator (bottom right)
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Image',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Icon(
                            config.key == 'profilePhoto'
                                ? Icons.person_add_alt_1
                                : Icons.cloud_upload_outlined,
                            size: 32,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          config.key == 'profilePhoto'
                              ? 'Add Profile Photo'
                              : config.label.startsWith('Upload ')
                                  ? config.label
                                  : 'Upload ${config.label}',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to select from gallery or camera',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (config.isRequired)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Required',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),

        // Validation error
        if (config.isRequired && !hasImage)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 14,
                  color: Colors.red.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  'This field is required',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDateField(BuildContext context, Color primaryColor) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      readOnly: true,
      decoration: InputDecoration(
        labelText: config.label,
        hintText: config.hint,
        prefixIcon: Icon(_getIconData(), color: primaryColor),
        suffixIcon: Icon(Icons.calendar_today, color: primaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
      ),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (date != null) {
          final dateString = '${date.day}/${date.month}/${date.year}';
          controller?.text = dateString;
          onChanged(dateString);
        }
      },
      validator: (value) {
        if (config.isRequired && (value == null || value.trim().isEmpty)) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  Widget _buildMultipleRoutesField(BuildContext context, Color primaryColor) {
    final selectedRoutes = (initialValue as List<RouteEntry>?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              config.label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddRouteDialog(context, primaryColor),
              icon: Icon(Icons.add, size: 18),
              label: Text('Add Route'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: selectedRoutes.isEmpty
              ? Column(
                  children: [
                    Icon(
                      Icons.route,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No routes added yet',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      config.hint,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              : Column(
                  children: selectedRoutes.map((route) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        border:
                            Border.all(color: primaryColor.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        leading: Icon(
                          Icons.route,
                          color: primaryColor,
                          size: 20,
                        ),
                        title: Text(
                          route.displayString,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            color: Colors.red.shade600,
                            size: 20,
                          ),
                          onPressed: () => _removeRoute(route),
                          tooltip: 'Remove route',
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        if (config.isRequired && selectedRoutes.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(
                  Icons.error_outline,
                  size: 14,
                  color: Colors.red.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  'Please add at least one route',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showAddRouteDialog(BuildContext context, Color primaryColor) {
    String? fromCity;
    String? toCity;
    final cities = IndiaCities.allCities;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Add New Route'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // From City Dropdown
                    SearchableDropdown(
                      items: cities,
                      value: fromCity,
                      labelText: 'From City',
                      hintText: 'Search and select departure city',
                      prefixIcon: Icon(Icons.location_on, color: primaryColor),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          fromCity = value;
                          // Reset toCity if it's the same as fromCity
                          if (toCity == fromCity) {
                            toCity = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    // To City Dropdown
                    SearchableDropdown(
                      items: cities.where((city) => city != fromCity).toList(),
                      value: toCity,
                      labelText: 'To City',
                      hintText: 'Search and select destination city',
                      prefixIcon:
                          Icon(Icons.location_on_outlined, color: primaryColor),
                      isRequired: true,
                      onChanged: (value) {
                        setState(() {
                          toCity = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed:
                      (fromCity != null && toCity != null && fromCity != toCity)
                          ? () {
                              _addRoute(fromCity!, toCity!);
                              Navigator.of(context).pop();
                            }
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Add Route'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _addRoute(String fromCity, String toCity) {
    final selectedRoutes = (initialValue as List<RouteEntry>?) ?? [];
    final newRoute = RouteEntry(
      fromCity: fromCity,
      toCity: toCity,
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );

    // Check if route already exists using RouteDataService
    if (!RouteDataService.routeExists(selectedRoutes, newRoute)) {
      final newList = List<RouteEntry>.from(selectedRoutes);
      newList.add(newRoute);
      onChanged(newList);
    }
  }

  void _removeRoute(RouteEntry routeToRemove) {
    final selectedRoutes = (initialValue as List<RouteEntry>?) ?? [];
    final newList =
        selectedRoutes.where((route) => route.id != routeToRemove.id).toList();
    onChanged(newList);
  }

  TextInputType _getKeyboardType() {
    switch (config.type) {
      case FormFieldType.phone:
        return TextInputType.phone;
      case FormFieldType.email:
        return TextInputType.emailAddress;
      case FormFieldType.number:
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }

  IconData _getIconData() {
    switch (config.icon) {
      case 'person':
        return Icons.person;
      case 'phone':
        return Icons.phone;
      case 'email':
        return Icons.email;
      case 'home':
        return Icons.home;
      case 'business':
        return Icons.business;
      case 'credit_card':
        return Icons.credit_card;
      case 'card_membership':
        return Icons.card_membership;
      case 'photo_camera':
        return Icons.photo_camera;
      case 'local_shipping':
        return Icons.local_shipping;
      case 'timeline':
        return Icons.timeline;
      case 'verified_user':
        return Icons.verified_user;
      case 'format_list_numbered':
        return Icons.format_list_numbered;
      case 'domain_verification':
        return Icons.domain_verification;
      case 'location_city':
        return Icons.location_city;
      case 'route':
        return Icons.route;
      case 'language':
        return Icons.language;
      case 'info':
        return Icons.info;
      case 'calendar_today':
        return Icons.calendar_today;
      default:
        return Icons.text_fields;
    }
  }
}
