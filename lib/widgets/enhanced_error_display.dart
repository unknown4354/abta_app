import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/firebase_error_handler.dart';

/// Enhanced Error Display Widget
/// Shows user-friendly error messages with appropriate styling based on error type
class EnhancedErrorDisplay extends StatelessWidget {
  final String errorMessage;
  final ErrorSeverity? severity;
  final String? suggestedAction;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  final bool showIcon;
  final bool showActionButton;

  const EnhancedErrorDisplay({
    Key? key,
    required this.errorMessage,
    this.severity,
    this.suggestedAction,
    this.onRetry,
    this.onDismiss,
    this.showIcon = true,
    this.showActionButton = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Determine colors based on severity
    final colors =
        _getColorsForSeverity(severity ?? ErrorSeverity.error, isDark);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors['background'],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors['border'] ?? Colors.transparent,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors['shadow'] ?? Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (showIcon) ...[
                Icon(
                  _getIconForSeverity(severity ?? ErrorSeverity.error),
                  color: colors['icon'],
                  size: 20,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  errorMessage,
                  style: TextStyle(
                    color: colors['text'],
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
              if (onDismiss != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onDismiss,
                  child: Icon(
                    Icons.close,
                    color: colors['icon'],
                    size: 18,
                  ),
                ),
              ],
            ],
          ),
          if (suggestedAction != null) ...[
            const SizedBox(height: 8),
            Text(
              suggestedAction!,
              style: TextStyle(
                color: colors['text']?.withOpacity(0.7),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (showActionButton && onRetry != null && _isRetryableError()) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors['button'],
                  foregroundColor: colors['buttonText'],
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Get colors based on error severity
  Map<String, Color?> _getColorsForSeverity(
      ErrorSeverity severity, bool isDark) {
    switch (severity) {
      case ErrorSeverity.warning:
        return {
          'background': isDark
              ? Colors.orange.withOpacity(0.1)
              : Colors.orange.withOpacity(0.05),
          'border': Colors.orange.withOpacity(0.3),
          'text': isDark ? Colors.orange.shade200 : Colors.orange.shade800,
          'icon': Colors.orange,
          'shadow': Colors.orange.withOpacity(0.1),
          'button': Colors.orange,
          'buttonText': Colors.white,
        };

      case ErrorSeverity.error:
        return {
          'background': isDark
              ? Colors.red.withOpacity(0.1)
              : Colors.red.withOpacity(0.05),
          'border': Colors.red.withOpacity(0.3),
          'text': isDark ? Colors.red.shade200 : Colors.red.shade800,
          'icon': Colors.red,
          'shadow': Colors.red.withOpacity(0.1),
          'button': Colors.red,
          'buttonText': Colors.white,
        };

      case ErrorSeverity.critical:
        return {
          'background': isDark
              ? Colors.red.shade900.withOpacity(0.2)
              : Colors.red.shade50,
          'border': Colors.red.shade600,
          'text': isDark ? Colors.red.shade100 : Colors.red.shade900,
          'icon': Colors.red.shade600,
          'shadow': Colors.red.withOpacity(0.2),
          'button': Colors.red.shade600,
          'buttonText': Colors.white,
        };
    }
  }

  /// Get icon based on error severity
  IconData _getIconForSeverity(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.warning:
        return Icons.warning_amber_rounded;
      case ErrorSeverity.error:
        return Icons.error_outline_rounded;
      case ErrorSeverity.critical:
        return Icons.error_rounded;
    }
  }

  /// Check if error is retryable
  bool _isRetryableError() {
    // Network errors and temporary issues are retryable
    return errorMessage.toLowerCase().contains('network') ||
        errorMessage.toLowerCase().contains('connection') ||
        errorMessage.toLowerCase().contains('try again') ||
        errorMessage.toLowerCase().contains('temporary');
  }
}

/// Snackbar-style error display
class EnhancedErrorSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    ErrorSeverity severity = ErrorSeverity.error,
    String? suggestedAction,
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    final snackBar = SnackBar(
      content: EnhancedErrorDisplay(
        errorMessage: message,
        severity: severity,
        suggestedAction: suggestedAction,
        onRetry: onRetry,
        showIcon: true,
        showActionButton: onRetry != null,
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      padding: EdgeInsets.zero,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  /// Show error for Firebase Auth exceptions
  static void showFirebaseError(
    BuildContext context,
    FirebaseAuthException exception, {
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    final message = FirebaseErrorHandler.getErrorMessage(exception);
    final severity = FirebaseErrorHandler.getErrorSeverity(exception);
    final suggestedAction = FirebaseErrorHandler.getSuggestedAction(exception);

    show(
      context,
      message: message,
      severity: severity,
      suggestedAction: suggestedAction,
      onRetry:
          FirebaseErrorHandler.isRetryableError(exception) ? onRetry : null,
      duration: duration,
    );
  }
}

/// Dialog-style error display
class EnhancedErrorDialog {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    ErrorSeverity severity = ErrorSeverity.error,
    String? suggestedAction,
    String? primaryButtonText,
    String? secondaryButtonText,
    VoidCallback? onPrimaryAction,
    VoidCallback? onSecondaryAction,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              _getIconForSeverity(severity),
              color: _getColorForSeverity(severity),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            if (suggestedAction != null) ...[
              const SizedBox(height: 12),
              Text(
                suggestedAction,
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (secondaryButtonText != null)
            TextButton(
              onPressed: onSecondaryAction ?? () => Navigator.of(context).pop(),
              child: Text(secondaryButtonText),
            ),
          if (primaryButtonText != null)
            ElevatedButton(
              onPressed: onPrimaryAction ?? () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _getColorForSeverity(severity),
                foregroundColor: Colors.white,
              ),
              child: Text(primaryButtonText),
            ),
        ],
      ),
    );
  }

  static IconData _getIconForSeverity(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.warning:
        return Icons.warning_amber_rounded;
      case ErrorSeverity.error:
        return Icons.error_outline_rounded;
      case ErrorSeverity.critical:
        return Icons.error_rounded;
    }
  }

  static Color _getColorForSeverity(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.warning:
        return Colors.orange;
      case ErrorSeverity.error:
        return Colors.red;
      case ErrorSeverity.critical:
        return Colors.red.shade600;
    }
  }
}
