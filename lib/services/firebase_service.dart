import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:io';
import 'dart:convert';

class FirebaseService extends GetxService {
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Observable user state - using a simple Map since we're not using Firebase Auth
  final RxMap<String, dynamic> user = <String, dynamic>{}.obs;

  // Collection references
  CollectionReference get users => _firestore.collection('users');
  CollectionReference get driverDetails =>
      _firestore.collection('driverDetails');
  CollectionReference get fleetOwnerDetails =>
      _firestore.collection('fleetOwnerDetails');

  @override
  void onInit() {
    super.onInit();
    // Initialize with empty user
    user.value = {};
  }

  static Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      // Initialize Firebase using the default configuration from google-services.json
      await Firebase.initializeApp();
      debugPrint('Firebase initialized successfully');
      _initialized = true;
      return true;
    } catch (e) {
      debugPrint('Failed to initialize Firebase: $e');
      _initialized = false;
      return false;
    }
  }

  // User management methods (without Firebase Auth)
  void setUser(Map<String, dynamic> userData) {
    user.value = userData;
  }

  void clearUser() {
    user.value = {};
  }

  bool get hasUser => user.isNotEmpty;

  // Firestore helper methods
  Future<void> saveUserData(
      String phoneNumber, Map<String, dynamic> userData) async {
    try {
      await users.doc(phoneNumber).set(userData, SetOptions(merge: true));
      debugPrint('User data saved for $phoneNumber');
    } catch (e) {
      debugPrint('Error saving user data: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUserData(String phoneNumber) async {
    try {
      final doc = await users.doc(phoneNumber).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching user data: $e');
      rethrow;
    }
  }

  Future<void> updateUserData(
      String phoneNumber, Map<String, dynamic> updates) async {
    try {
      await users.doc(phoneNumber).update(updates);
      debugPrint('User data updated for $phoneNumber');
    } catch (e) {
      debugPrint('Error updating user data: $e');
      rethrow;
    }
  }

  Future<void> deleteUserData(String phoneNumber) async {
    try {
      await users.doc(phoneNumber).delete();
      debugPrint('User data deleted for $phoneNumber');
    } catch (e) {
      debugPrint('Error deleting user data: $e');
      rethrow;
    }
  }

  // Driver details methods
  Future<void> saveDriverDetails(
      String phoneNumber, Map<String, dynamic> driverData) async {
    try {
      await driverDetails
          .doc(phoneNumber)
          .set(driverData, SetOptions(merge: true));
      debugPrint('Driver details saved for $phoneNumber');
    } catch (e) {
      debugPrint('Error saving driver details: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getDriverDetails(String phoneNumber) async {
    try {
      final doc = await driverDetails.doc(phoneNumber).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching driver details: $e');
      rethrow;
    }
  }

  // Fleet owner details methods
  Future<void> saveFleetOwnerDetails(
      String phoneNumber, Map<String, dynamic> fleetOwnerData) async {
    try {
      await fleetOwnerDetails
          .doc(phoneNumber)
          .set(fleetOwnerData, SetOptions(merge: true));
      debugPrint('Fleet owner details saved for $phoneNumber');
    } catch (e) {
      debugPrint('Error saving fleet owner details: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getFleetOwnerDetails(String phoneNumber) async {
    try {
      final doc = await fleetOwnerDetails.doc(phoneNumber).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching fleet owner details: $e');
      rethrow;
    }
  }

  // Query methods
  Future<List<Map<String, dynamic>>> getDriversByLocation(
      String location) async {
    try {
      final query = await driverDetails
          .where('location', isEqualTo: location)
          .where('isActive', isEqualTo: true)
          .get();

      return query.docs
          .map((doc) =>
              {'phoneNumber': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      debugPrint('Error fetching drivers by location: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getFleetOwnersByLocation(
      String location) async {
    try {
      final query = await fleetOwnerDetails
          .where('location', isEqualTo: location)
          .where('isActive', isEqualTo: true)
          .get();

      return query.docs
          .map((doc) =>
              {'phoneNumber': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      debugPrint('Error fetching fleet owners by location: $e');
      rethrow;
    }
  }

  // Utility methods
  Stream<DocumentSnapshot> getUserDataStream(String phoneNumber) {
    return users.doc(phoneNumber).snapshots();
  }

  Future<bool> userExists(String phoneNumber) async {
    try {
      final doc = await users.doc(phoneNumber).get();
      return doc.exists;
    } catch (e) {
      debugPrint('Error checking if user exists: $e');
      return false;
    }
  }

  // Upload file to Firebase Storage
  Future<String> uploadFile(File file, String path) async {
    try {
      debugPrint('Uploading file to Firebase Storage: $path');

      // Create a reference to the file location
      final ref = _storage.ref().child(path);

      // Set metadata for the file
      final metadata = SettableMetadata(
        contentType: _getMimeType(file.path),
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      // Upload the file
      final uploadTask = ref.putFile(file, metadata);

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get the download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      debugPrint('File uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading file to Firebase Storage: $e');
      throw Exception('Failed to upload file: ${e.toString()}');
    }
  }

  // Upload file with progress tracking
  Future<String> uploadFileWithProgress(
    File file,
    String path, {
    Function(double)? onProgress,
  }) async {
    try {
      debugPrint('Uploading file to Firebase Storage: $path');

      // Create a reference to the file location
      final ref = _storage.ref().child(path);

      // Set metadata for the file
      final metadata = SettableMetadata(
        contentType: _getMimeType(file.path),
        customMetadata: {
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      // Upload the file
      final uploadTask = ref.putFile(file, metadata);

      // Listen to upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        if (snapshot.totalBytes > 0 && onProgress != null) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
          debugPrint(
              'Upload progress: ${(progress * 100).toStringAsFixed(1)}% - ${snapshot.bytesTransferred}/${snapshot.totalBytes} bytes');
        }
      });

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get the download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      debugPrint('File uploaded successfully: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading file to Firebase Storage: $e');
      throw Exception('Failed to upload file: ${e.toString()}');
    }
  }

  // Delete file from Firebase Storage
  Future<void> deleteFile(String path) async {
    try {
      debugPrint('Deleting file from Firebase Storage: $path');
      final ref = _storage.ref().child(path);
      await ref.delete();
      debugPrint('File deleted successfully: $path');
    } catch (e) {
      debugPrint('Error deleting file from Firebase Storage: $e');
      throw Exception('Failed to delete file: ${e.toString()}');
    }
  }

  // Upload multiple files
  Future<List<String>> uploadMultipleFiles(
      List<File> files, String basePath) async {
    try {
      final List<String> downloadUrls = [];

      for (int i = 0; i < files.length; i++) {
        final file = files[i];
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_$i.${file.path.split('.').last}';
        final filePath = '$basePath/$fileName';

        final downloadUrl = await uploadFile(file, filePath);
        downloadUrls.add(downloadUrl);
      }

      return downloadUrls;
    } catch (e) {
      debugPrint('Error uploading multiple files: $e');
      throw Exception('Failed to upload files: ${e.toString()}');
    }
  }

  // Helper method to get MIME type
  String _getMimeType(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  // Cleanup method
  void dispose() {
    clearUser();
    super.onClose();
  }
}
