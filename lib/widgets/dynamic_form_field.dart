import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/registration_form_fields.dart';
import '../models/india_cities.dart';
import 'searchable_dropdown.dart';
import 'package:flutter/foundation.dart';

class DynamicFormField extends StatefulWidget {
  final FormFieldConfig config;
  final Map<String, dynamic> formData;
  final Function(String key, dynamic value) onChanged;
  final bool isDark;

  const DynamicFormField({
    Key? key,
    required this.config,
    required this.formData,
    required this.onChanged,
    required this.isDark,
  }) : super(key: key);

  @override
  State<DynamicFormField> createState() => _DynamicFormFieldState();
}

class _DynamicFormFieldState extends State<DynamicFormField> {
  late TextEditingController _textController;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.formData[widget.config.key]?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.config.type) {
      case FormFieldType.text:
      case FormFieldType.email:
      case FormFieldType.phone:
        return _buildTextFormField();
      case FormFieldType.number:
        return _buildNumberFormField();
      case FormFieldType.dropdown:
        return _buildDropdownField();
      case FormFieldType.multiSelect:
        return _buildMultiSelectField();
      case FormFieldType.compactMultiSelect:
        return _buildCompactMultiSelectField();
      case FormFieldType.radio:
        return _buildRadioField();
      case FormFieldType.yesNo:
        return _buildYesNoField();
      case FormFieldType.image:
        return _buildImageField();
      case FormFieldType.address:
        return _buildAddressField();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextFormField() {
    return TextFormField(
      controller: _textController,
      readOnly: widget.config.isReadOnly,
      maxLength: widget.config.maxLength,
      keyboardType: widget.config.type == FormFieldType.email
          ? TextInputType.emailAddress
          : widget.config.type == FormFieldType.phone
              ? TextInputType.phone
              : TextInputType.text,
      inputFormatters: widget.config.type == FormFieldType.phone
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      style: TextStyle(
        color: widget.isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: widget.config.label,
        hintText: widget.config.hint,
        prefixIcon: Icon(_getIconData(widget.config.icon)),
        suffixIcon: widget.config.isRequired
            ? Icon(Icons.star, color: Colors.red, size: 12)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: widget.isDark ? Colors.grey[800] : Colors.grey[50],
      ),
      validator: (value) {
        if (widget.config.isRequired &&
            (value == null || value.trim().isEmpty)) {
          return '${widget.config.label} is required';
        }

        // Skip PAN and GST validation in development mode
        if (kDebugMode &&
            (widget.config.key == 'panNumber' ||
                widget.config.key == 'gstNumber')) {
          return null; // Bypass validation in dev mode
        }

        if (widget.config.type == FormFieldType.email &&
            value != null &&
            value.isNotEmpty) {
          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
            return 'Please enter a valid email address';
          }
        }

        if (widget.config.type == FormFieldType.phone &&
            value != null &&
            value.isNotEmpty) {
          if (value.length < 10) {
            return 'Please enter a valid phone number';
          }
        }

        return null;
      },
      onChanged: (value) {
        widget.onChanged(widget.config.key, value);
      },
    );
  }

  Widget _buildNumberFormField() {
    return TextFormField(
      controller: _textController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: TextStyle(
        color: widget.isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: widget.config.label,
        hintText: widget.config.hint,
        prefixIcon: Icon(_getIconData(widget.config.icon)),
        suffixIcon: widget.config.isRequired
            ? Icon(Icons.star, color: Colors.red, size: 12)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: widget.isDark ? Colors.grey[800] : Colors.grey[50],
      ),
      validator: (value) {
        if (widget.config.isRequired &&
            (value == null || value.trim().isEmpty)) {
          return '${widget.config.label} is required';
        }

        if (value != null && value.isNotEmpty) {
          final number = int.tryParse(value);
          if (number == null || number < 0) {
            return 'Please enter a valid number';
          }
        }

        return null;
      },
      onChanged: (value) {
        widget.onChanged(widget.config.key, value);
      },
    );
  }

  Widget _buildDropdownField() {
    final currentValue = widget.formData[widget.config.key] as String?;
    final options = widget.config.options ?? [];

    return DropdownButtonFormField<String>(
      value: options.contains(currentValue) ? currentValue : null,
      style: TextStyle(
        color: widget.isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: widget.config.label,
        hintText: widget.config.hint,
        prefixIcon: Icon(_getIconData(widget.config.icon)),
        suffixIcon: widget.config.isRequired
            ? Icon(Icons.star, color: Colors.red, size: 12)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: widget.isDark ? Colors.grey[800] : Colors.grey[50],
      ),
      dropdownColor: widget.isDark ? Colors.grey[800] : Colors.white,
      items: options.map((String option) {
        return DropdownMenuItem<String>(
          value: option,
          child: Text(option),
        );
      }).toList(),
      onChanged: (String? newValue) {
        widget.onChanged(widget.config.key, newValue);
      },
      validator: (value) {
        if (widget.config.isRequired && value == null) {
          return '${widget.config.label} is required';
        }
        return null;
      },
    );
  }

  Widget _buildMultiSelectField() {
    final currentValues =
        widget.formData[widget.config.key] as List<String>? ?? [];
    final options = widget.config.options ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.config.label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        if (widget.config.isRequired)
          Text(
            ' *',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        const SizedBox(height: 8),
        Text(
          widget.config.hint,
          style: TextStyle(
            fontSize: 12,
            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = currentValues.contains(option);
            return FilterChip(
              selected: isSelected,
              label: Text(option),
              onSelected: (bool selected) {
                final newValues = List<String>.from(currentValues);
                if (selected) {
                  newValues.add(option);
                } else {
                  newValues.remove(option);
                }
                widget.onChanged(widget.config.key, newValues);
              },
              selectedColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              checkmarkColor: Theme.of(context).colorScheme.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCompactMultiSelectField() {
    final currentValues =
        widget.formData[widget.config.key] as List<String>? ?? [];
    final options = widget.config.options ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.config.label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        if (widget.config.isRequired)
          Text(
            ' *',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        const SizedBox(height: 8),
        Text(
          widget.config.hint,
          style: TextStyle(
            fontSize: 12,
            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = currentValues.contains(option);
            return FilterChip(
              selected: isSelected,
              label: Text(option),
              onSelected: (bool selected) {
                final newValues = List<String>.from(currentValues);
                if (selected) {
                  newValues.add(option);
                } else {
                  newValues.remove(option);
                }
                widget.onChanged(widget.config.key, newValues);
              },
              selectedColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              checkmarkColor: Theme.of(context).colorScheme.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRadioField() {
    final currentValue = widget.formData[widget.config.key] as String?;
    final options = widget.config.options ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.config.label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        if (widget.config.isRequired)
          Text(
            ' *',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        const SizedBox(height: 8),
        Text(
          widget.config.hint,
          style: TextStyle(
            fontSize: 12,
            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        ...options.map((option) {
          return RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: currentValue,
            onChanged: (String? value) {
              widget.onChanged(widget.config.key, value);
            },
            activeColor: Theme.of(context).colorScheme.primary,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildYesNoField() {
    final currentValue = widget.formData[widget.config.key] as bool?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.config.label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        if (widget.config.isRequired)
          Text(
            ' *',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        const SizedBox(height: 8),
        Text(
          widget.config.hint,
          style: TextStyle(
            fontSize: 12,
            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: RadioListTile<bool>(
                title: Text('yes'.tr),
                value: true,
                groupValue: currentValue,
                onChanged: (bool? value) {
                  widget.onChanged(widget.config.key, value);
                },
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            Expanded(
              child: RadioListTile<bool>(
                title: Text('no'.tr),
                value: false,
                groupValue: currentValue,
                onChanged: (bool? value) {
                  widget.onChanged(widget.config.key, value);
                },
                activeColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageField() {
    final currentImagePath = widget.formData[widget.config.key] as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.config.label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        if (widget.config.isRequired)
          Text(
            ' *',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        const SizedBox(height: 8),
        Text(
          widget.config.hint,
          style: TextStyle(
            fontSize: 12,
            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.grey[800] : Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.isDark ? Colors.grey[600]! : Colors.grey[300]!,
                style: BorderStyle.solid,
              ),
            ),
            child: (_selectedImage != null || currentImagePath != null)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _selectedImage != null
                        ? Image.file(_selectedImage!, fit: BoxFit.cover)
                        : Image.network(currentImagePath!, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: 40,
                        color:
                            widget.isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to upload image',
                        style: TextStyle(
                          color: widget.isDark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressField() {
    return Column(
      children: [
        TextFormField(
          controller: _textController,
          maxLines: 3,
          style: TextStyle(
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
          decoration: InputDecoration(
            labelText: widget.config.label,
            hintText: widget.config.hint,
            prefixIcon: Icon(_getIconData(widget.config.icon)),
            suffixIcon: widget.config.isRequired
                ? Icon(Icons.star, color: Colors.red, size: 12)
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: widget.isDark ? Colors.grey[800] : Colors.grey[50],
            alignLabelWithHint: true,
          ),
          validator: (value) {
            if (widget.config.isRequired &&
                (value == null || value.trim().isEmpty)) {
              return '${widget.config.label} is required';
            }
            return null;
          },
          onChanged: (value) {
            widget.onChanged(widget.config.key, value);
          },
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
      widget.onChanged(widget.config.key, image.path);
    }
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'person':
        return Icons.person_outline;
      case 'phone':
        return Icons.phone_outlined;
      case 'phone_android':
        return Icons.phone_android_outlined;
      case 'email':
        return Icons.email_outlined;
      case 'photo_camera':
        return Icons.photo_camera_outlined;
      case 'language':
        return Icons.language_outlined;
      case 'timeline':
        return Icons.timeline_outlined;
      case 'info':
        return Icons.info_outlined;
      case 'person_pin':
        return Icons.person_pin_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'credit_card':
        return Icons.credit_card_outlined;
      case 'card_membership':
        return Icons.card_membership_outlined;
      case 'local_shipping':
        return Icons.local_shipping_outlined;
      case 'verified_user':
        return Icons.verified_user_outlined;
      case 'business':
        return Icons.business_outlined;
      case 'format_list_numbered':
        return Icons.format_list_numbered_outlined;
      case 'domain_verification':
        return Icons.domain_verification_outlined;
      case 'location_city':
        return Icons.location_city_outlined;
      case 'route':
        return Icons.route_outlined;
      case 'business_center':
        return Icons.business_center_outlined;
      case 'map':
        return Icons.map_outlined;
      case 'inventory':
        return Icons.inventory_outlined;
      case 'scale':
        return Icons.scale_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
