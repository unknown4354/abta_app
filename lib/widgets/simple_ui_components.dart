import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Large, simple button designed for easy tapping and clear understanding
class BigSimpleButton extends StatelessWidget {
  final String text;
  final String? description;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final bool isLoading;
  final bool isPrimary;

  const BigSimpleButton({
    Key? key,
    required this.text,
    this.description,
    this.icon,
    this.onPressed,
    this.color,
    this.isLoading = false,
    this.isPrimary = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Material(
        elevation: isPrimary ? 4 : 1,
        shadowColor: effectiveColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color:
                  isPrimary ? effectiveColor : effectiveColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: !isPrimary
                  ? Border.all(color: effectiveColor, width: 2)
                  : null,
            ),
            child: isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isPrimary ? Colors.white : effectiveColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Please wait...',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: isPrimary ? Colors.white : effectiveColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            Icon(
                              icon,
                              size: 32,
                              color: isPrimary ? Colors.white : effectiveColor,
                            ),
                            const SizedBox(width: 16),
                          ],
                          Flexible(
                            child: Text(
                              text,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color:
                                    isPrimary ? Colors.white : effectiveColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          description!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isPrimary
                                ? Colors.white.withOpacity(0.9)
                                : effectiveColor.withOpacity(0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Simple input field with clear labels and helper text
class SimpleInputField extends StatelessWidget {
  final String label;
  final String? helperText;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool isRequired;
  final int? maxLength;

  const SimpleInputField({
    Key? key,
    required this.label,
    this.helperText,
    this.hintText,
    this.controller,
    this.onChanged,
    this.errorText,
    this.icon,
    this.keyboardType,
    this.isRequired = false,
    this.maxLength,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label with clear indication of required fields
          Row(
            children: [
              Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              if (isRequired) ...[
                const SizedBox(width: 4),
                Text(
                  '*',
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),

          if (helperText != null) ...[
            const SizedBox(height: 4),
            Text(
              helperText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],

          const SizedBox(height: 8),

          // Input field with large touch target
          TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            maxLength: maxLength,
            style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16),
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: icon != null ? Icon(icon, size: 24) : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: theme.colorScheme.outline,
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: theme.colorScheme.error,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.all(20),
              filled: true,
              fillColor: theme.colorScheme.surface,
              counterText: '',
              errorText: errorText,
              errorStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Large, easy-to-understand card for main actions
class SimpleActionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final bool showArrow;

  const SimpleActionCard({
    Key? key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.color,
    this.showArrow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = color ?? theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Material(
        elevation: 2,
        shadowColor: cardColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: cardColor.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Icon container
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: cardColor,
                  ),
                ),

                const SizedBox(width: 20),

                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow indicator
                if (showArrow) ...[
                  const SizedBox(width: 12),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Clear success/error message with appropriate styling
class SimpleStatusMessage extends StatelessWidget {
  final String message;
  final bool isSuccess;
  final IconData? icon;
  final VoidCallback? onDismiss;

  const SimpleStatusMessage({
    Key? key,
    required this.message,
    this.isSuccess = true,
    this.icon,
    this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = isSuccess ? Colors.green : theme.colorScheme.error;
    final statusIcon = icon ?? (isSuccess ? Icons.check_circle : Icons.error);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: statusColor.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onDismiss,
              child: Icon(
                Icons.close,
                color: statusColor,
                size: 24,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Simple progress indicator with clear text
class SimpleProgressIndicator extends StatelessWidget {
  final String message;
  final double? progress; // 0.0 to 1.0, null for indeterminate

  const SimpleProgressIndicator({
    Key? key,
    required this.message,
    this.progress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (progress != null)
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            )
          else
            const LinearProgressIndicator(
              minHeight: 8,
            ),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            Text(
              '${(progress! * 100).round()}% Complete',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Simple dialog with clear choices
class SimpleDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? primaryButtonText;
  final String? secondaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;
  final IconData? icon;
  final Color? iconColor;

  const SimpleDialog({
    Key? key,
    required this.title,
    required this.message,
    this.primaryButtonText,
    this.secondaryButtonText,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.icon,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      (iconColor ?? theme.colorScheme.primary).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: iconColor ?? theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (primaryButtonText != null || secondaryButtonText != null)
              Row(
                children: [
                  if (secondaryButtonText != null)
                    Expanded(
                      child: BigSimpleButton(
                        text: secondaryButtonText!,
                        onPressed: onSecondaryPressed ??
                            () => Navigator.of(context).pop(),
                        isPrimary: false,
                      ),
                    ),
                  if (primaryButtonText != null && secondaryButtonText != null)
                    const SizedBox(width: 12),
                  if (primaryButtonText != null)
                    Expanded(
                      child: BigSimpleButton(
                        text: primaryButtonText!,
                        onPressed: onPrimaryPressed ??
                            () => Navigator.of(context).pop(),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Simple step indicator for multi-step processes
class SimpleStepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String>? stepTitles;

  const SimpleStepIndicator({
    Key? key,
    required this.currentStep,
    required this.totalSteps,
    this.stepTitles,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Step $currentStep of $totalSteps',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: currentStep / totalSteps,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          if (stepTitles != null && currentStep <= stepTitles!.length) ...[
            const SizedBox(height: 12),
            Text(
              stepTitles![currentStep - 1],
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Helper function to show simple snackbar with clear messaging
void showSimpleSnackBar({
  required String message,
  bool isSuccess = true,
  Duration duration = const Duration(seconds: 4),
}) {
  Get.snackbar(
    isSuccess ? '✓ Success' : '⚠ Alert',
    message,
    snackPosition: SnackPosition.TOP,
    backgroundColor: isSuccess
        ? Colors.green.withOpacity(0.9)
        : Colors.orange.withOpacity(0.9),
    colorText: Colors.white,
    duration: duration,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    icon: Icon(
      isSuccess ? Icons.check_circle : Icons.warning,
      color: Colors.white,
      size: 28,
    ),
    shouldIconPulse: false,
    barBlur: 0,
  );
}

/// Helper function to show simple confirmation dialog
Future<bool> showSimpleConfirmation({
  required String title,
  required String message,
  String confirmText = 'Yes',
  String cancelText = 'No',
  IconData? icon,
  Color? iconColor,
}) async {
  final result = await Get.dialog<bool>(
    SimpleDialog(
      title: title,
      message: message,
      primaryButtonText: confirmText,
      secondaryButtonText: cancelText,
      icon: icon,
      iconColor: iconColor,
      onPrimaryPressed: () => Get.back(result: true),
      onSecondaryPressed: () => Get.back(result: false),
    ),
  );

  return result ?? false;
}
