import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../controllers/auth_controller_firebase.dart';
import '../../services/profile_service.dart';
import '../../utils/navigation_utils.dart';

class EditProfileView extends StatelessWidget {
  EditProfileView({Key? key}) : super(key: key);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthControllerFirebase>();
    final profileService = Get.find<ProfileService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);

    // Initialize controllers with current user data
    _nameController.text = authController.userData['name'] ?? '';
    _emailController.text = authController.userData['email'] ?? '';
    _phoneController.text = authController.userData['phone'] ?? '';
    // Determine which address field to edit based on user roles (matching registration logic)
    final selectedRoles =
        authController.userData['selectedRoles'] as List<dynamic>? ?? [];
    final bool hasBusinessRoles = selectedRoles.any((role) =>
        role.toString().contains('fleetOwner') ||
        role.toString().contains('broker') ||
        role.toString().contains('transporter'));

    if (hasBusinessRoles) {
      // Show business address for business roles
      _addressController.text = authController.userData['businessAddress'] ??
          authController.userData['address'] ??
          '';
    } else {
      // Show home address for drivers
      _addressController.text = authController.userData['homeAddress'] ??
          authController.userData['address'] ??
          '';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => NavigationUtils.pop(context),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Obx(() => Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor:
                                isDark ? Colors.grey[700] : Colors.grey[300],
                            backgroundImage: (profileService
                                    .profileImageUrl.value.isNotEmpty)
                                ? profileService.profileImageUrl.value
                                        .startsWith('data:')
                                    ? MemoryImage(_decodeBase64Image(
                                        profileService.profileImageUrl.value))
                                    : NetworkImage(profileService
                                        .profileImageUrl.value) as ImageProvider
                                : null,
                            child: (profileService
                                    .profileImageUrl.value.isEmpty)
                                ? Icon(Icons.person,
                                    size: 50,
                                    color: isDark ? Colors.black : Colors.white)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.camera_alt,
                                    color: Colors.white, size: 20),
                                onPressed: () {
                                  profileService
                                      .showImagePickerOptions(context);
                                },
                              ),
                            ),
                          ),
                        ],
                      )),
                ),
                const SizedBox(height: 32),
                _buildTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  icon: Icons.person_outline,
                  validator: profileService.validateName,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: profileService.validateEmail,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: profileService.validatePhone,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _addressController,
                  label: hasBusinessRoles ? 'Business Address' : 'Home Address',
                  icon: hasBusinessRoles ? Icons.business : Icons.home,
                  keyboardType: TextInputType.streetAddress,
                  validator: null, // Address is optional
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Obx(() => ElevatedButton(
                        onPressed: profileService.isLoading.value
                            ? null
                            : () async {
                                if (_formKey.currentState!.validate()) {
                                  try {
                                    await profileService.updateProfile(
                                      name: _nameController.text,
                                      email: _emailController.text,
                                      phone: _phoneController.text,
                                      address:
                                          _addressController.text.isNotEmpty
                                              ? _addressController.text
                                              : null,
                                    );

                                    // Show success message
                                    NavigationUtils.showSuccessSnackBar(
                                      context,
                                      message: 'Profile updated successfully',
                                    );

                                    // Navigate back
                                    NavigationUtils.pop(context);
                                  } catch (e) {
                                    debugPrint('Error updating profile: $e');
                                    NavigationUtils.showErrorSnackBar(
                                      context,
                                      message: e.toString(),
                                    );
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: profileService.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to decode base64 images
  Uint8List _decodeBase64Image(String base64String) {
    // Remove the data URL prefix if present
    final base64Data = base64String.split(',').last;
    return base64Decode(base64Data);
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      keyboardType: keyboardType,
      validator: validator,
    );
  }
}
