import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Widget that provides haptic feedback and sound for important actions
class AccessibleButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isImportant;
  final Color? color;
  final String? semanticLabel;

  const AccessibleButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isImportant = false,
    this.color,
    this.semanticLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel ?? text,
      hint: isImportant ? 'Important action' : null,
      button: true,
      enabled: onPressed != null,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: ElevatedButton(
          onPressed: onPressed != null
              ? () {
                  // Provide haptic feedback for important actions
                  if (isImportant) {
                    HapticFeedback.mediumImpact();
                  } else {
                    HapticFeedback.lightImpact();
                  }
                  onPressed!();
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? theme.colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            minimumSize: const Size(double.infinity, 56),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 24),
                const SizedBox(width: 12),
              ],
              Text(
                text,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text widget with improved accessibility for screen readers
class AccessibleText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final String? semanticLabel;
  final bool isHeading;
  final bool isImportant;

  const AccessibleText(
    this.text, {
    Key? key,
    this.style,
    this.textAlign,
    this.semanticLabel,
    this.isHeading = false,
    this.isImportant = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? text,
      header: isHeading,
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
      ),
    );
  }
}

/// Card with proper accessibility labels and focus management
class AccessibleCard extends StatelessWidget {
  final String title;
  final String? description;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? color;
  final Widget? child;

  const AccessibleCard({
    Key? key,
    required this.title,
    this.description,
    this.icon,
    this.onTap,
    this.color,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = color ?? theme.colorScheme.primary;

    final semanticLabel = description != null ? '$title. $description' : title;

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      enabled: onTap != null,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Material(
          elevation: 2,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap != null
                ? () {
                    HapticFeedback.lightImpact();
                    onTap!();
                  }
                : null,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: cardColor.withValues(alpha: 0.2),
                ),
              ),
              child: child ??
                  Row(
                    children: [
                      if (icon != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cardColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            icon,
                            size: 28,
                            color: cardColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (description != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                description!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (onTap != null)
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Input field with enhanced accessibility
class AccessibleInputField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? helperText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool isRequired;
  final bool obscureText;
  final IconData? prefixIcon;
  final String? semanticLabel;

  const AccessibleInputField({
    Key? key,
    required this.label,
    this.hint,
    this.helperText,
    this.controller,
    this.onChanged,
    this.errorText,
    this.keyboardType,
    this.isRequired = false,
    this.obscureText = false,
    this.prefixIcon,
    this.semanticLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: semanticLabel ?? '$label${isRequired ? ' required' : ''}',
      hint: helperText,
      textField: true,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label
            RichText(
              text: TextSpan(
                text: label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  if (isRequired)
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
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

            TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: keyboardType,
              obscureText: obscureText,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline,
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.colorScheme.error,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.all(16),
                filled: true,
                fillColor: theme.colorScheme.surface,
                errorText: errorText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Progress indicator with accessibility announcements
class AccessibleProgress extends StatelessWidget {
  final double? value;
  final String? label;
  final String? semanticLabel;

  const AccessibleProgress({
    Key? key,
    this.value,
    this.label,
    this.semanticLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressText =
        value != null ? '${(value! * 100).round()}% complete' : 'Loading';

    return Semantics(
      label: semanticLabel ??
          (label != null ? '$label. $progressText' : progressText),
      value: progressText,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (label != null) ...[
              Text(
                label!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],
            LinearProgressIndicator(
              value: value,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            if (value != null) ...[
              const SizedBox(height: 8),
              Text(
                progressText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Alert with proper accessibility handling
class AccessibleAlert extends StatelessWidget {
  final String title;
  final String message;
  final AlertType type;
  final VoidCallback? onDismiss;
  final bool autoDismiss;

  const AccessibleAlert({
    Key? key,
    required this.title,
    required this.message,
    this.type = AlertType.info,
    this.onDismiss,
    this.autoDismiss = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color backgroundColor;
    Color textColor;
    IconData iconData;

    switch (type) {
      case AlertType.success:
        backgroundColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green;
        iconData = Icons.check_circle;
        break;
      case AlertType.error:
        backgroundColor = theme.colorScheme.errorContainer;
        textColor = theme.colorScheme.error;
        iconData = Icons.error;
        break;
      case AlertType.warning:
        backgroundColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange;
        iconData = Icons.warning;
        break;
      case AlertType.info:
        backgroundColor =
            theme.colorScheme.primaryContainer.withValues(alpha: 0.3);
        textColor = theme.colorScheme.primary;
        iconData = Icons.info;
        break;
    }

    return Semantics(
      label: '$title. $message',
      hint: type == AlertType.error ? 'Error message' : null,
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: textColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(
              iconData,
              color: textColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (onDismiss != null)
              IconButton(
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close,
                  color: textColor,
                  size: 20,
                ),
                tooltip: 'Dismiss',
              ),
          ],
        ),
      ),
    );
  }
}

enum AlertType { success, error, warning, info }

/// Helper function to show accessible snackbar
void showAccessibleSnackBar({
  required String message,
  AlertType type = AlertType.info,
  Duration duration = const Duration(seconds: 4),
}) {
  Color backgroundColor;
  IconData icon;
  String prefix;

  switch (type) {
    case AlertType.success:
      backgroundColor = Colors.green;
      icon = Icons.check_circle;
      prefix = 'Success';
      break;
    case AlertType.error:
      backgroundColor = Colors.red;
      icon = Icons.error;
      prefix = 'Error';
      break;
    case AlertType.warning:
      backgroundColor = Colors.orange;
      icon = Icons.warning;
      prefix = 'Warning';
      break;
    case AlertType.info:
      backgroundColor = Colors.blue;
      icon = Icons.info;
      prefix = 'Information';
      break;
  }

  Get.snackbar(
    prefix,
    message,
    snackPosition: SnackPosition.TOP,
    backgroundColor: backgroundColor.withValues(alpha: 0.9),
    colorText: Colors.white,
    duration: duration,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    icon: Icon(icon, color: Colors.white, size: 28),
    shouldIconPulse: false,
    barBlur: 0,
    // Accessibility
    overlayBlur: 0,
    forwardAnimationCurve: Curves.easeOut,
    reverseAnimationCurve: Curves.easeIn,
  );

  // Provide haptic feedback
  if (type == AlertType.error) {
    HapticFeedback.heavyImpact();
  } else if (type == AlertType.success) {
    HapticFeedback.lightImpact();
  }
}
