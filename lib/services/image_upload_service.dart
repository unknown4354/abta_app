import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'firebase_service.dart';
import '../utils/navigation_utils.dart';

class ImageUploadService extends GetxController {
  static ImageUploadService get to => Get.find();

  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final ImagePicker _imagePicker = ImagePicker();

  // Observable variables
  final RxBool isUploading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxString currentUploadPath = ''.obs;
  final RxString currentUploadField =
      ''.obs; // Track which field is currently uploading

  // Upload profile photo
  Future<String?> uploadProfilePhoto(String userId,
      {String fieldKey = 'profilePhoto'}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return null;

      isUploading.value = true;
      uploadProgress.value = 0.0;
      currentUploadField.value = fieldKey;

      final file = File(image.path);
      final fileName =
          'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'pfp/$fileName';

      currentUploadPath.value = path;

      final downloadUrl = await _firebaseService.uploadFileWithProgress(
        file,
        path,
        onProgress: (progress) {
          uploadProgress.value = progress;
        },
      );

      debugPrint('Profile photo uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading profile photo: $e');
      throw Exception('Failed to upload profile photo: ${e.toString()}');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      currentUploadPath.value = '';
      currentUploadField.value = '';
    }
  }

  // Take profile photo with camera
  Future<String?> takeProfilePhoto(String userId,
      {String fieldKey = 'profilePhoto'}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return null;

      isUploading.value = true;
      uploadProgress.value = 0.0;
      currentUploadField.value = fieldKey;

      final file = File(image.path);
      final fileName =
          'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'pfp/$fileName';

      currentUploadPath.value = path;

      final downloadUrl = await _firebaseService.uploadFileWithProgress(
        file,
        path,
        onProgress: (progress) {
          uploadProgress.value = progress;
        },
      );

      debugPrint('Profile photo captured and uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('Error taking and uploading profile photo: $e');
      throw Exception('Failed to capture profile photo: ${e.toString()}');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      currentUploadPath.value = '';
      currentUploadField.value = '';
    }
  }

  // Upload document (license, PAN, etc.)
  Future<String?> uploadDocument(String userId, String documentType,
      {String? fieldKey}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (image == null) return null;

      isUploading.value = true;
      uploadProgress.value = 0.0;
      currentUploadField.value = fieldKey ?? documentType;

      final file = File(image.path);
      final fileName =
          '${documentType}_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'documents/$documentType/$fileName';

      currentUploadPath.value = path;

      final downloadUrl = await _firebaseService.uploadFileWithProgress(
        file,
        path,
        onProgress: (progress) {
          uploadProgress.value = progress;
        },
      );

      debugPrint('Document uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading document: $e');
      throw Exception('Failed to upload document: ${e.toString()}');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      currentUploadPath.value = '';
      currentUploadField.value = '';
    }
  }

  // Take document photo with camera
  Future<String?> captureDocument(String userId, String documentType,
      {String? fieldKey}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );

      if (image == null) return null;

      isUploading.value = true;
      uploadProgress.value = 0.0;
      currentUploadField.value = fieldKey ?? documentType;

      final file = File(image.path);
      final fileName =
          '${documentType}_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'documents/$documentType/$fileName';

      currentUploadPath.value = path;

      final downloadUrl = await _firebaseService.uploadFileWithProgress(
        file,
        path,
        onProgress: (progress) {
          uploadProgress.value = progress;
        },
      );

      debugPrint('Document captured and uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('Error capturing document: $e');
      throw Exception('Failed to capture document: ${e.toString()}');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      currentUploadPath.value = '';
      currentUploadField.value = '';
    }
  }

  // Upload multiple images (for vehicle photos, etc.)
  Future<List<String>> uploadMultipleImages(String userId, String category,
      {int maxImages = 5}) async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (images.isEmpty) return [];

      // Limit the number of images
      final limitedImages = images.take(maxImages).toList();

      isUploading.value = true;
      uploadProgress.value = 0.0;

      final List<String> downloadUrls = [];

      for (int i = 0; i < limitedImages.length; i++) {
        final image = limitedImages[i];
        final file = File(image.path);
        final fileName =
            '${category}_${userId}_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final path = '$category/$fileName';

        currentUploadPath.value = path;

        final downloadUrl = await _firebaseService.uploadFileWithProgress(
          file,
          path,
          onProgress: (fileProgress) {
            // Calculate overall progress: (completed files + current file progress) / total files
            final overallProgress = (i + fileProgress) / limitedImages.length;
            uploadProgress.value = overallProgress;
          },
        );
        downloadUrls.add(downloadUrl);
      }

      debugPrint('Multiple images uploaded: ${downloadUrls.length} files');
      return downloadUrls;
    } catch (e) {
      debugPrint('Error uploading multiple images: $e');
      throw Exception('Failed to upload images: ${e.toString()}');
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      currentUploadPath.value = '';
      currentUploadField.value = '';
    }
  }

  // Delete uploaded image
  Future<void> deleteImage(String imagePath) async {
    try {
      await _firebaseService.deleteFile(imagePath);
      debugPrint('Image deleted: $imagePath');
    } catch (e) {
      debugPrint('Error deleting image: $e');
      throw Exception('Failed to delete image: ${e.toString()}');
    }
  }

  // Reset upload state (useful when navigation changes or to clear stuck states)
  void resetUploadState() {
    isUploading.value = false;
    uploadProgress.value = 0.0;
    currentUploadPath.value = '';
    currentUploadField.value = '';
  }

  // Check if a specific field is currently uploading
  bool isFieldUploading(String fieldKey) {
    return isUploading.value && currentUploadField.value == fieldKey;
  }

  // Show image picker options bottom sheet
  void showImagePickerOptions(
    BuildContext context, {
    required Function(String?) onImageSelected,
    required String userId,
    String documentType = 'profile',
    bool showRemoveOption = false,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                Text(
                  'Select Image Source',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 20),

                // Gallery option
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.photo_library, color: Colors.blue),
                  ),
                  title: const Text('Choose from Gallery'),
                  subtitle: const Text('Select from your photo library'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    try {
                      String? imageUrl;
                      if (documentType == 'profile') {
                        imageUrl = await uploadProfilePhoto(userId,
                            fieldKey: 'profilePhoto');
                      } else {
                        imageUrl = await uploadDocument(userId, documentType);
                      }
                      onImageSelected(imageUrl);

                      if (imageUrl != null) {
                        NavigationUtils.showSuccessSnackBar(
                          context,
                          message: 'Image uploaded successfully',
                        );
                      }
                    } catch (e) {
                      NavigationUtils.showErrorSnackBar(
                        context,
                        message: e.toString(),
                      );
                    }
                  },
                ),

                // Camera option
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.photo_camera, color: Colors.green),
                  ),
                  title: const Text('Take Photo'),
                  subtitle: const Text('Capture with camera'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    try {
                      String? imageUrl;
                      if (documentType == 'profile') {
                        imageUrl = await takeProfilePhoto(userId,
                            fieldKey: 'profilePhoto');
                      } else {
                        imageUrl = await captureDocument(userId, documentType);
                      }
                      onImageSelected(imageUrl);

                      if (imageUrl != null) {
                        NavigationUtils.showSuccessSnackBar(
                          context,
                          message: 'Photo captured and uploaded successfully',
                        );
                      }
                    } catch (e) {
                      NavigationUtils.showErrorSnackBar(
                        context,
                        message: e.toString(),
                      );
                    }
                  },
                ),

                // Remove option (if applicable)
                if (showRemoveOption)
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.delete, color: Colors.red),
                    ),
                    title: const Text('Remove Photo'),
                    subtitle: const Text('Remove current image'),
                    onTap: () {
                      Navigator.of(context).pop();
                      onImageSelected(null);
                      NavigationUtils.showSuccessSnackBar(
                        context,
                        message: 'Image removed',
                      );
                    },
                  ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // Get image picker options for documents with specific instructions
  void showDocumentPickerOptions(
    BuildContext context, {
    required Function(String?) onImageSelected,
    required String userId,
    required String documentType,
    required String documentTitle,
    bool showRemoveOption = false,
    String? fieldKey,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                Text(
                  'Upload $documentTitle',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Please ensure the document is clear and all details are visible',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                // Gallery option
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.photo_library, color: Colors.blue),
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    try {
                      final imageUrl = await uploadDocument(
                          userId, documentType,
                          fieldKey: fieldKey);
                      onImageSelected(imageUrl);

                      if (imageUrl != null) {
                        NavigationUtils.showSuccessSnackBar(
                          context,
                          message: '$documentTitle uploaded successfully',
                        );
                      }
                    } catch (e) {
                      NavigationUtils.showErrorSnackBar(
                        context,
                        message: e.toString(),
                      );
                    }
                  },
                ),

                // Camera option
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.photo_camera, color: Colors.green),
                  ),
                  title: const Text('Take Photo'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    try {
                      final imageUrl = await captureDocument(
                          userId, documentType,
                          fieldKey: fieldKey);
                      onImageSelected(imageUrl);

                      if (imageUrl != null) {
                        NavigationUtils.showSuccessSnackBar(
                          context,
                          message:
                              '$documentTitle captured and uploaded successfully',
                        );
                      }
                    } catch (e) {
                      NavigationUtils.showErrorSnackBar(
                        context,
                        message: e.toString(),
                      );
                    }
                  },
                ),

                // Remove option (if applicable)
                if (showRemoveOption)
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.delete, color: Colors.red),
                    ),
                    title: const Text('Remove Document'),
                    onTap: () {
                      Navigator.of(context).pop();
                      onImageSelected(null);
                      NavigationUtils.showSuccessSnackBar(
                        context,
                        message: '$documentTitle removed',
                      );
                    },
                  ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}
