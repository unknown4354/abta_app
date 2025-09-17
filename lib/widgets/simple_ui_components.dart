import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/responsive_utils.dart';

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
      margin: EdgeInsets.symmetric(vertical: context.responsiveSpacing()),
      child: Material(
        elevation: ResponsiveUtils.getResponsiveElevation(
          context,
          mobile: isPrimary ? 4 : 1,
          tablet: isPrimary ? 6 : 2,
          desktop: isPrimary ? 8 : 3,
        ),
        shadowColor: effectiveColor.withOpacity(0.3),
        borderRadius: context.responsiveBorderRadius(),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: context.responsiveBorderRadius(),
          child: Container(
            constraints: BoxConstraints(
              minHeight: context.responsiveButtonHeight(),
            ),
            padding: context.responsivePadding(),
            decoration: BoxDecoration(
              color: isPrimary
                  ? effectiveColor
                  : effectiveColor.withOpacity(0.1),
              borderRadius: context.responsiveBorderRadius(),
              border: !isPrimary
                  ? Border.all(color: effectiveColor, width: 2)
                  : null,
            ),
            child: isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: context.responsiveIconSize(24),
                        width: context.responsiveIconSize(24),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isPrimary ? Colors.white : effectiveColor,
                          ),
                        ),
                      ),
                      SizedBox(width: context.responsiveSpacing()),
                      Flexible(
                        child: Text(
                          'Please wait...',
                          style: context.responsiveTextStyle(
                            theme.textTheme.titleLarge?.copyWith(
                              color: isPrimary ? Colors.white : effectiveColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          overflow: TextOverflow.ellipsis,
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
                              size: context.responsiveIconSize(32),
                              color: isPrimary ? Colors.white : effectiveColor,
                            ),
                            SizedBox(width: context.responsiveSpacing()),
                          ],
                          Flexible(
                            child: Text(
                              text,
                              style: context.responsiveTextStyle(
                                theme.textTheme.titleLarge?.copyWith(
                                  color: isPrimary
                                      ? Colors.white
                                      : effectiveColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20,
                                ),
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                      if (description != null) ...[
                        SizedBox(height: context.responsiveSpacing()),
                        Text(
                          description!,
                          style: context.responsiveTextStyle(
                            theme.textTheme.bodyMedium?.copyWith(
                              color: isPrimary
                                  ? Colors.white.withOpacity(0.9)
                                  : effectiveColor.withOpacity(0.8),
                            ),
                          ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.visible,
                          softWrap: true,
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
      margin: EdgeInsets.symmetric(vertical: context.responsiveSpacing()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label with clear indication of required fields
          Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  style: context.responsiveTextStyle(
                    theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isRequired) ...[
                SizedBox(
                  width: context.responsiveSpacing(
                    mobile: 4,
                    tablet: 6,
                    desktop: 8,
                  ),
                ),
                Text(
                  '*',
                  style: context.responsiveTextStyle(
                    TextStyle(
                      color: theme.colorScheme.error,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),

          if (helperText != null) ...[
            SizedBox(
              height: context.responsiveSpacing(
                mobile: 4,
                tablet: 6,
                desktop: 8,
              ),
            ),
            Text(
              helperText!,
              style: context.responsiveTextStyle(
                theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ],

          SizedBox(height: context.responsiveSpacing()),

          // Input field with large touch target
          TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            maxLength: maxLength,
            style: context.responsiveTextStyle(
              theme.textTheme.bodyLarge?.copyWith(fontSize: 16),
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: context.responsiveTextStyle(
                theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                ),
              ),
              prefixIcon: icon != null
                  ? Icon(icon, size: context.responsiveIconSize(24))
                  : null,
              border: OutlineInputBorder(
                borderRadius: context.responsiveBorderRadius(),
                borderSide: BorderSide(
                  color: theme.colorScheme.outline,
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: context.responsiveBorderRadius(),
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: context.responsiveBorderRadius(),
                borderSide: BorderSide(
                  color: theme.colorScheme.error,
                  width: 2,
                ),
              ),
              contentPadding: context.responsivePadding(
                mobile: 16,
                tablet: 20,
                desktop: 24,
              ),
              filled: true,
              fillColor: theme.colorScheme.surface,
              counterText: '',
              errorText: errorText,
              errorStyle: context.responsiveTextStyle(
                theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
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
      margin: EdgeInsets.symmetric(vertical: context.responsiveSpacing()),
      child: Material(
        elevation: ResponsiveUtils.getResponsiveElevation(context),
        shadowColor: cardColor.withOpacity(0.2),
        borderRadius: context.responsiveBorderRadius(),
        child: InkWell(
          onTap: onTap,
          borderRadius: context.responsiveBorderRadius(),
          child: Container(
            constraints: BoxConstraints(
              minHeight: context.responsiveButtonHeight(
                mobile: 80,
                tablet: 90,
                desktop: 100,
              ),
            ),
            padding: context.responsivePadding(),
            decoration: BoxDecoration(
              color: cardColor.withOpacity(0.05),
              borderRadius: context.responsiveBorderRadius(),
              border: Border.all(color: cardColor.withOpacity(0.2), width: 1),
            ),
            child: Row(
              children: [
                // Icon container
                Container(
                  padding: EdgeInsets.all(context.responsiveSpacing()),
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.15),
                    borderRadius: context.responsiveBorderRadius(),
                  ),
                  child: Icon(
                    icon,
                    size: context.responsiveIconSize(32),
                    color: cardColor,
                  ),
                ),

                SizedBox(width: context.responsiveSpacing()),

                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: context.responsiveTextStyle(
                          theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      SizedBox(
                        height: context.responsiveSpacing(
                          mobile: 4,
                          tablet: 6,
                          desktop: 8,
                        ),
                      ),
                      Text(
                        description,
                        style: context.responsiveTextStyle(
                          theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),

                // Arrow indicator
                if (showArrow) ...[
                  SizedBox(width: context.responsiveSpacing()),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: context.responsiveIconSize(20),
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
      margin: EdgeInsets.symmetric(vertical: context.responsiveSpacing()),
      padding: context.responsivePadding(),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: context.responsiveBorderRadius(),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: context.responsiveIconSize(28),
          ),
          SizedBox(width: context.responsiveSpacing()),
          Expanded(
            child: Text(
              message,
              style: context.responsiveTextStyle(
                theme.textTheme.bodyLarge?.copyWith(
                  color: statusColor.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ),
          if (onDismiss != null) ...[
            SizedBox(width: context.responsiveSpacing()),
            GestureDetector(
              onTap: onDismiss,
              child: Icon(
                Icons.close,
                color: statusColor,
                size: context.responsiveIconSize(24),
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
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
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
            const LinearProgressIndicator(minHeight: 8),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (iconColor ?? theme.colorScheme.primary).withOpacity(
                    0.1,
                  ),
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
                        onPressed:
                            onSecondaryPressed ??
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
                        onPressed:
                            onPrimaryPressed ??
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
