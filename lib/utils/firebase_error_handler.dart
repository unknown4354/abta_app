import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Comprehensive Firebase Auth Error Handler
/// Provides user-friendly error messages for all Firebase Auth error codes
class FirebaseErrorHandler {
  /// Get user-friendly error message for Firebase Auth exceptions
  static String getErrorMessage(FirebaseAuthException exception) {
    debugPrint('Firebase Auth Error: ${exception.code} - ${exception.message}');

    switch (exception.code) {
      // Phone Authentication Errors
      case 'invalid-phone-number':
        return 'Please enter a valid phone number with country code (e.g., +91 9876543210)';

      case 'invalid-verification-code':
        return 'Invalid OTP code. Please check the 6-digit code and try again';

      case 'invalid-verification-id':
        return 'Verification session expired. Please request a new OTP';

      case 'session-expired':
        return 'OTP has expired. Please request a new verification code';

      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later or contact support';

      case 'app-not-authorized':
        return 'App not authorized for phone authentication. Please contact support';

      case 'captcha-check-failed':
        return 'Security verification failed. Please try again';

      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again';

      case 'too-many-requests':
        return 'Too many attempts. Please wait 30 minutes before trying again';

      case 'operation-not-allowed':
        return 'Phone authentication is not enabled. Please contact support';

      case 'user-disabled':
        return 'This account has been disabled. Please contact support';

      case 'user-not-found':
        return 'No account found with this phone number. Please register first';

      case 'account-exists-with-different-credential':
        return 'An account already exists with this phone number using a different sign-in method';

      case 'credential-already-in-use':
        return 'This phone number is already linked to another account';

      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password';

      case 'email-already-in-use':
        return 'An account already exists with this email address';

      case 'invalid-email':
        return 'Please enter a valid email address';

      case 'requires-recent-login':
        return 'For security reasons, please sign in again';

      case 'provider-already-linked':
        return 'This sign-in method is already linked to your account';

      case 'no-such-provider':
        return 'This sign-in method is not available';

      case 'invalid-credential':
        return 'Invalid credentials. Please check your information and try again';

      case 'wrong-password':
        return 'Incorrect password. Please try again';

      case 'too-many-requests':
        return 'Too many failed attempts. Please wait before trying again';

      case 'network-error':
        return 'Network connection error. Please check your internet and try again';

      case 'internal-error':
        return 'An internal error occurred. Please try again later';

      case 'invalid-api-key':
        return 'App configuration error. Please contact support';

      case 'app-deleted':
        return 'App has been deleted. Please contact support';

      case 'app-not-authorized':
        return 'App not authorized. Please contact support';

      case 'argument-error':
        return 'Invalid input provided. Please check your information';

      case 'invalid-app-credential':
        return 'Invalid app credentials. Please contact support';

      case 'invalid-user-token':
        return 'Session expired. Please sign in again';

      case 'invalid-tenant-id':
        return 'Invalid tenant configuration. Please contact support';

      case 'not-authorized':
        return 'You are not authorized to perform this action';

      case 'operation-not-supported-in-this-environment':
        return 'This operation is not supported in your current environment';

      case 'popup-blocked':
        return 'Popup was blocked by browser. Please allow popups and try again';

      case 'popup-closed-by-user':
        return 'Sign-in was cancelled';

      case 'unauthorized-domain':
        return 'This domain is not authorized for sign-in';

      case 'web-storage-unsupported':
        return 'Web storage is not supported in your browser';

      case 'expired-action-code':
        return 'Action code has expired. Please request a new one';

      case 'invalid-action-code':
        return 'Invalid action code. Please check the link and try again';

      case 'missing-action-code':
        return 'Action code is missing. Please check the link and try again';

      case 'missing-email':
        return 'Email address is required';

      case 'missing-password':
        return 'Password is required';

      case 'missing-phone-number':
        return 'Phone number is required';

      case 'missing-verification-code':
        return 'Verification code is required';

      case 'missing-verification-id':
        return 'Verification ID is missing. Please request a new OTP';

      case 'phone-number-already-exists':
        return 'This phone number is already registered. Please sign in instead';

      case 'project-not-found':
        return 'Project configuration error. Please contact support';

      case 'rejected-credential':
        return 'Sign-in was rejected. Please try again';

      case 'second-factor-already-in-use':
        return 'This second factor is already in use';

      case 'maximum-second-factor-count-exceeded':
        return 'Maximum number of second factors reached';

      case 'unsupported-first-factor':
        return 'This sign-in method is not supported as a first factor';

      case 'user-mismatch':
        return 'User mismatch. Please sign in with the correct account';

      case 'user-token-expired':
        return 'Your session has expired. Please sign in again';

      case 'web-api-not-available':
        return 'Web API not available. Please try again later';

      case 'web-context-already-presented':
        return 'Web context already presented';

      case 'web-context-cancelled':
        return 'Web sign-in was cancelled';

      case 'app-verification-user-interaction-failure':
        return 'App verification failed. Please try again';

      case 'captcha-check-failed':
        return 'Security verification failed. Please try again';

      case 'invalid-app-verification-response':
        return 'Invalid app verification response. Please try again';

      case 'invalid-client-id':
        return 'Invalid client configuration. Please contact support';

      case 'invalid-continue-uri':
        return 'Invalid continue URI. Please contact support';

      case 'invalid-custom-token':
        return 'Invalid custom token. Please contact support';

      case 'invalid-dynamic-link-domain':
        return 'Invalid dynamic link domain. Please contact support';

      case 'invalid-oauth-provider':
        return 'Invalid OAuth provider. Please contact support';

      case 'invalid-oauth-client-id':
        return 'Invalid OAuth client ID. Please contact support';

      case 'invalid-recipient-email':
        return 'Invalid recipient email. Please contact support';

      case 'invalid-sender':
        return 'Invalid sender. Please contact support';

      case 'invalid-verification-code':
        return 'Invalid verification code. Please check and try again';

      case 'missing-ios-bundle-id':
        return 'Missing iOS bundle ID. Please contact support';

      case 'missing-android-pkg-name':
        return 'Missing Android package name. Please contact support';

      case 'missing-continue-uri':
        return 'Missing continue URI. Please contact support';

      case 'missing-oauth-client-id':
        return 'Missing OAuth client ID. Please contact support';

      case 'missing-oauth-provider':
        return 'Missing OAuth provider. Please contact support';

      case 'missing-recipient-email':
        return 'Missing recipient email. Please contact support';

      case 'missing-sender':
        return 'Missing sender. Please contact support';

      case 'missing-verification-code':
        return 'Missing verification code. Please enter the OTP';

      case 'missing-verification-id':
        return 'Missing verification ID. Please request a new OTP';

      case 'phone-number-already-exists':
        return 'This phone number is already registered. Please sign in instead';

      case 'supports-email-change':
        return 'Email change is supported for this account';

      case 'email-change-needs-verification':
        return 'Email change requires verification';

      case 'second-factor-required':
        return 'Second factor authentication is required';

      case 'unsupported-persistence-type':
        return 'Unsupported persistence type. Please contact support';

      case 'unsupported-tenant-operation':
        return 'Unsupported tenant operation. Please contact support';

      case 'unverified-email':
        return 'Please verify your email address before proceeding';

      case 'user-not-found':
        return 'No account found with this phone number. Please register first';

      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password';

      case 'web-storage-unsupported':
        return 'Web storage is not supported in your browser';

      // Default case for unknown errors
      default:
        debugPrint('Unknown Firebase Auth Error: ${exception.code}');
        return _getGenericErrorMessage(exception);
    }
  }

  /// Get generic error message for unknown Firebase errors
  static String _getGenericErrorMessage(FirebaseAuthException exception) {
    if (exception.message != null && exception.message!.isNotEmpty) {
      return 'Authentication error: ${exception.message}';
    }

    return 'An unexpected error occurred. Please try again later';
  }

  /// Check if error is retryable
  static bool isRetryableError(FirebaseAuthException exception) {
    final retryableCodes = [
      'network-request-failed',
      'network-error',
      'internal-error',
      'web-api-not-available',
      'app-verification-user-interaction-failure',
      'captcha-check-failed',
    ];

    return retryableCodes.contains(exception.code);
  }

  /// Check if error requires user action
  static bool requiresUserAction(FirebaseAuthException exception) {
    final userActionCodes = [
      'invalid-phone-number',
      'invalid-verification-code',
      'missing-verification-code',
      'weak-password',
      'invalid-email',
      'email-already-in-use',
      'phone-number-already-exists',
    ];

    return userActionCodes.contains(exception.code);
  }

  /// Check if error is a rate limiting error
  static bool isRateLimitError(FirebaseAuthException exception) {
    final rateLimitCodes = [
      'too-many-requests',
      'quota-exceeded',
    ];

    return rateLimitCodes.contains(exception.code);
  }

  /// Get suggested action for the error
  static String getSuggestedAction(FirebaseAuthException exception) {
    if (isRateLimitError(exception)) {
      return 'Please wait 30 minutes before trying again';
    }

    if (exception.code == 'invalid-phone-number') {
      return 'Please enter a valid phone number with country code';
    }

    if (exception.code == 'invalid-verification-code') {
      return 'Please check the 6-digit OTP and try again';
    }

    if (exception.code == 'session-expired') {
      return 'Please request a new OTP';
    }

    if (exception.code == 'network-request-failed' ||
        exception.code == 'network-error') {
      return 'Please check your internet connection and try again';
    }

    return 'Please try again';
  }

  /// Get error severity level
  static ErrorSeverity getErrorSeverity(FirebaseAuthException exception) {
    // Critical errors that prevent authentication
    final criticalCodes = [
      'app-not-authorized',
      'operation-not-allowed',
      'invalid-api-key',
      'app-deleted',
      'project-not-found',
    ];

    // Warning errors that can be retried
    final warningCodes = [
      'network-request-failed',
      'network-error',
      'internal-error',
      'captcha-check-failed',
    ];

    if (criticalCodes.contains(exception.code)) {
      return ErrorSeverity.critical;
    } else if (warningCodes.contains(exception.code)) {
      return ErrorSeverity.warning;
    } else {
      return ErrorSeverity.error;
    }
  }
}

/// Error severity levels
enum ErrorSeverity {
  warning, // User can retry
  error, // User needs to fix input
  critical, // System/configuration issue
}
