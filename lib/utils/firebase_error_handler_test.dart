import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_error_handler.dart';

void main() {
  group('FirebaseErrorHandler Tests', () {
    test('should return user-friendly message for invalid phone number', () {
      final exception = FirebaseAuthException(
        code: 'invalid-phone-number',
        message: 'The phone number format is incorrect.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('valid phone number'));
      expect(message, contains('country code'));
    });

    test('should return user-friendly message for invalid verification code',
        () {
      final exception = FirebaseAuthException(
        code: 'invalid-verification-code',
        message:
            'The SMS verification code used to create the phone auth credential is invalid.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('Invalid OTP code'));
      expect(message, contains('6-digit code'));
    });

    test('should return user-friendly message for session expired', () {
      final exception = FirebaseAuthException(
        code: 'session-expired',
        message: 'The SMS code has expired.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('OTP has expired'));
      expect(message, contains('request a new verification code'));
    });

    test('should return user-friendly message for too many requests', () {
      final exception = FirebaseAuthException(
        code: 'too-many-requests',
        message: 'Too many requests.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('Too many attempts'));
      expect(message, contains('wait 30 minutes'));
    });

    test('should return user-friendly message for network error', () {
      final exception = FirebaseAuthException(
        code: 'network-request-failed',
        message: 'Network request failed.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('Network error'));
      expect(message, contains('internet connection'));
    });

    test('should return user-friendly message for quota exceeded', () {
      final exception = FirebaseAuthException(
        code: 'quota-exceeded',
        message: 'SMS quota exceeded.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('SMS quota exceeded'));
      expect(message, contains('contact support'));
    });

    test('should return user-friendly message for app not authorized', () {
      final exception = FirebaseAuthException(
        code: 'app-not-authorized',
        message: 'App not authorized.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('App not authorized'));
      expect(message, contains('contact support'));
    });

    test('should return generic message for unknown error codes', () {
      final exception = FirebaseAuthException(
        code: 'unknown-error-code',
        message: 'Some unknown error occurred.',
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('Authentication error'));
      expect(message, contains('Some unknown error occurred'));
    });

    test('should return generic message for null message', () {
      final exception = FirebaseAuthException(
        code: 'unknown-error-code',
        message: null,
      );

      final message = FirebaseErrorHandler.getErrorMessage(exception);

      expect(message, contains('unexpected error occurred'));
    });

    test('should correctly identify retryable errors', () {
      final retryableExceptions = [
        FirebaseAuthException(code: 'network-request-failed'),
        FirebaseAuthException(code: 'network-error'),
        FirebaseAuthException(code: 'internal-error'),
        FirebaseAuthException(code: 'web-api-not-available'),
        FirebaseAuthException(
            code: 'app-verification-user-interaction-failure'),
        FirebaseAuthException(code: 'captcha-check-failed'),
      ];

      for (final exception in retryableExceptions) {
        expect(FirebaseErrorHandler.isRetryableError(exception), isTrue);
      }
    });

    test('should correctly identify non-retryable errors', () {
      final nonRetryableExceptions = [
        FirebaseAuthException(code: 'invalid-phone-number'),
        FirebaseAuthException(code: 'invalid-verification-code'),
        FirebaseAuthException(code: 'too-many-requests'),
        FirebaseAuthException(code: 'app-not-authorized'),
      ];

      for (final exception in nonRetryableExceptions) {
        expect(FirebaseErrorHandler.isRetryableError(exception), isFalse);
      }
    });

    test('should correctly identify rate limit errors', () {
      final rateLimitExceptions = [
        FirebaseAuthException(code: 'too-many-requests'),
        FirebaseAuthException(code: 'quota-exceeded'),
      ];

      for (final exception in rateLimitExceptions) {
        expect(FirebaseErrorHandler.isRateLimitError(exception), isTrue);
      }
    });

    test('should correctly identify non-rate limit errors', () {
      final nonRateLimitExceptions = [
        FirebaseAuthException(code: 'invalid-phone-number'),
        FirebaseAuthException(code: 'network-error'),
        FirebaseAuthException(code: 'app-not-authorized'),
      ];

      for (final exception in nonRateLimitExceptions) {
        expect(FirebaseErrorHandler.isRateLimitError(exception), isFalse);
      }
    });

    test('should correctly identify user action required errors', () {
      final userActionExceptions = [
        FirebaseAuthException(code: 'invalid-phone-number'),
        FirebaseAuthException(code: 'invalid-verification-code'),
        FirebaseAuthException(code: 'missing-verification-code'),
        FirebaseAuthException(code: 'weak-password'),
        FirebaseAuthException(code: 'invalid-email'),
        FirebaseAuthException(code: 'email-already-in-use'),
        FirebaseAuthException(code: 'phone-number-already-exists'),
      ];

      for (final exception in userActionExceptions) {
        expect(FirebaseErrorHandler.requiresUserAction(exception), isTrue);
      }
    });

    test('should correctly identify non-user action required errors', () {
      final nonUserActionExceptions = [
        FirebaseAuthException(code: 'network-error'),
        FirebaseAuthException(code: 'app-not-authorized'),
        FirebaseAuthException(code: 'too-many-requests'),
      ];

      for (final exception in nonUserActionExceptions) {
        expect(FirebaseErrorHandler.requiresUserAction(exception), isFalse);
      }
    });

    test('should return correct error severity levels', () {
      // Critical errors
      expect(
        FirebaseErrorHandler.getErrorSeverity(
          FirebaseAuthException(code: 'app-not-authorized'),
        ),
        equals(ErrorSeverity.critical),
      );

      expect(
        FirebaseErrorHandler.getErrorSeverity(
          FirebaseAuthException(code: 'operation-not-allowed'),
        ),
        equals(ErrorSeverity.critical),
      );

      // Warning errors
      expect(
        FirebaseErrorHandler.getErrorSeverity(
          FirebaseAuthException(code: 'network-request-failed'),
        ),
        equals(ErrorSeverity.warning),
      );

      expect(
        FirebaseErrorHandler.getErrorSeverity(
          FirebaseAuthException(code: 'internal-error'),
        ),
        equals(ErrorSeverity.warning),
      );

      // Regular errors
      expect(
        FirebaseErrorHandler.getErrorSeverity(
          FirebaseAuthException(code: 'invalid-phone-number'),
        ),
        equals(ErrorSeverity.error),
      );

      expect(
        FirebaseErrorHandler.getErrorSeverity(
          FirebaseAuthException(code: 'invalid-verification-code'),
        ),
        equals(ErrorSeverity.error),
      );
    });

    test('should return appropriate suggested actions', () {
      expect(
        FirebaseErrorHandler.getSuggestedAction(
          FirebaseAuthException(code: 'too-many-requests'),
        ),
        contains('wait 30 minutes'),
      );

      expect(
        FirebaseErrorHandler.getSuggestedAction(
          FirebaseAuthException(code: 'invalid-phone-number'),
        ),
        contains('valid phone number'),
      );

      expect(
        FirebaseErrorHandler.getSuggestedAction(
          FirebaseAuthException(code: 'invalid-verification-code'),
        ),
        contains('check the 6-digit OTP'),
      );

      expect(
        FirebaseErrorHandler.getSuggestedAction(
          FirebaseAuthException(code: 'session-expired'),
        ),
        contains('request a new OTP'),
      );

      expect(
        FirebaseErrorHandler.getSuggestedAction(
          FirebaseAuthException(code: 'network-request-failed'),
        ),
        contains('check your internet connection'),
      );
    });
  });
}
