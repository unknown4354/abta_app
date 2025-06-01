import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'dart:async';

class FirebaseService extends GetxService {
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Observable user state
  Rx<User?> user = Rx<User?>(null);

  // For OTP verification
  final RxString verificationId = ''.obs;
  var resendToken = Rx<int?>(null);

  // Collection references
  CollectionReference get users => _firestore.collection('users');
  CollectionReference get driverDetails =>
      _firestore.collection('driverDetails');
  CollectionReference get fleetOwnerDetails =>
      _firestore.collection('fleetOwnerDetails');

  // Development helper for testing - use a fixed verification ID in development
  // to bypass SMS verification
  bool _isDevMode = false; // Set to false for production
  final String _devVerificationId = '123456';
  final String _devTestOTP = '123456'; // Test OTP code for development

  // Getter for dev mode
  bool get isDevMode => _isDevMode;

  @override
  void onInit() {
    super.onInit();
    user.value = _auth.currentUser;
    _auth.authStateChanges().listen((User? user) {
      this.user.value = user;
    });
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

  // Phone Authentication Methods
  Future<String> sendOTP(String phoneNumber) async {
    try {
      // Reset verification ID to prevent using old values
      verificationId.value = '';

      if (_isDevMode && kDebugMode) {
        // In dev mode, use a predefined verification ID
        verificationId.value = _devVerificationId;
        return _devVerificationId;
      }

      final completer = Completer<String>();

      // Configure the phone auth settings
      await _auth.setSettings(
        appVerificationDisabledForTesting: kDebugMode,
      );

      // Ensure the phone number is in E.164 format
      final formattedPhone =
          phoneNumber.startsWith('+') ? phoneNumber : '+91$phoneNumber';

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification completed (rare on most devices)
          try {
            await _auth.signInWithCredential(credential);
            if (!completer.isCompleted) {
              completer.complete(verificationId.value);
            }
          } catch (e) {
            if (!completer.isCompleted) {
              completer.completeError(e);
            }
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Verification failed: ${e.code} - ${e.message}');
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
        },
        codeSent: (String vId, int? resendToken) {
          verificationId.value = vId;
          this.resendToken.value = resendToken;
          if (!completer.isCompleted) {
            completer.complete(vId);
          }
        },
        codeAutoRetrievalTimeout: (String vId) {
          // Only update the verification ID if not already completed
          verificationId.value = vId;
          if (!completer.isCompleted) {
            completer.complete(vId);
          }
        },
        forceResendingToken: resendToken.value,
      );

      // Wait for the verification ID with a timeout
      final result = await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          if (verificationId.value.isNotEmpty) {
            return verificationId.value;
          }
          throw TimeoutException('OTP request timed out. Please try again.');
        },
      );

      return result;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Exception in sendOTP: ${e.code}, ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error in sendOTP: $e');
      rethrow;
    }
  }

  Future<void> verifyOTP(String otp) async {
    try {
      if (_isDevMode && kDebugMode) {
        if (otp == _devTestOTP) {
          return;
        }
        throw FirebaseAuthException(
          code: 'invalid-verification-code',
          message: 'Invalid OTP code',
        );
      }

      // Check if verificationId is empty
      if (verificationId.value.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-verification-id',
          message: 'Verification ID is missing. Please request a new OTP.',
        );
      }

      // Create the credential with a null check
      final vId = verificationId.value;
      if (vId.isEmpty) {
        throw FirebaseAuthException(
          code: 'missing-verification-id',
          message: 'Verification ID is missing or invalid.',
        );
      }

      // Log for debugging
      debugPrint('Attempting to verify OTP with verification ID: $vId');

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: vId,
        smsCode: otp,
      );

      // Attempt to sign in
      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      debugPrint(
          'Firebase Auth Exception in verifyOTP: ${e.code}, ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error in verifyOTP: $e');
      rethrow;
    }
  }

  // Register a new user with email and password
  Future<UserCredential> registerWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // Login with email and password
  Future<UserCredential> loginWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  // Store user basic details
  Future<void> storeUserDetails(String userId, Map<String, dynamic> userData,
      {bool merge = false}) async {
    try {
      if (merge) {
        await users.doc(userId).set(userData, SetOptions(merge: true));
      } else {
        await users.doc(userId).set(userData);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Store driver details
  Future<void> storeDriverDetails(
      String userId, Map<String, dynamic> driverData) async {
    try {
      await driverDetails.doc(userId).set(driverData);
    } catch (e) {
      rethrow;
    }
  }

  // Store fleet owner details
  Future<void> storeFleetOwnerDetails(
      String userId, Map<String, dynamic> fleetOwnerData) async {
    try {
      await fleetOwnerDetails.doc(userId).set(fleetOwnerData);
    } catch (e) {
      rethrow;
    }
  }

  // Get user details
  Future<DocumentSnapshot> getUserDetails(String userId) async {
    try {
      return await users.doc(userId).get();
    } catch (e) {
      rethrow;
    }
  }

  // Get complete user profile combining Auth and Firestore data
  Future<Map<String, dynamic>> getFullUserProfile() async {
    Map<String, dynamic> userData = {};

    try {
      User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        debugPrint('Warning: No authenticated user found');
        return userData; // Return empty map instead of throwing exception
      }

      // Get basic Auth data, handling potential nulls
      userData = {
        'uid': currentUser.uid,
        'email': currentUser.email,
        'phoneNumber': currentUser.phoneNumber,
        'displayName': currentUser.displayName,
        'photoURL': currentUser.photoURL,
        'emailVerified': currentUser.emailVerified,
      };

      // Filter out null values to avoid null reference issues
      userData.removeWhere((key, value) => value == null);

      // Get additional Firestore data
      try {
        DocumentSnapshot userDoc = await getUserDetails(currentUser.uid);
        if (userDoc.exists && userDoc.data() != null) {
          Map<String, dynamic> firestoreData =
              userDoc.data() as Map<String, dynamic>;
          // Filter out null values from Firestore data
          firestoreData.removeWhere((key, value) => value == null);

          // Merge data, with Firestore data taking precedence
          userData.addAll(firestoreData);
        }
      } catch (e) {
        debugPrint('Error getting Firestore user data: $e');
        // Continue with just Auth data if Firestore fetch fails
      }

      return userData;
    } catch (e) {
      debugPrint('Error getting full user profile: $e');
      return userData; // Return empty map or whatever partial data we have
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      // Check if the email exists by attempting to fetch sign-in methods
      List<String> methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } catch (e) {
      rethrow;
    }
  }

  // Check if phone number exists
  Future<bool> phoneNumberExists(String phone) async {
    try {
      // Query the users collection to check if the phone number exists
      QuerySnapshot querySnapshot =
          await users.where('phone', isEqualTo: phone).limit(1).get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // Password reset
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }
}
