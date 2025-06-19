import 'package:flutter/material.dart';

class LoadingButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double height;
  final ButtonStyle? style;
  final bool isPrimary;

  const LoadingButton({
    Key? key,
    required this.onPressed,
    required this.isLoading,
    required this.label,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 56,
    this.style,
    this.isPrimary = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisabled = onPressed == null || isLoading;

    // Create button style with better UX
    final buttonStyle = style ??
        (isPrimary
            ? ElevatedButton.styleFrom(
                backgroundColor: backgroundColor ?? theme.colorScheme.primary,
                foregroundColor: textColor ?? theme.colorScheme.onPrimary,
                elevation: isDisabled ? 0 : 2,
                shadowColor: theme.colorScheme.shadow.withOpacity(0.3),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: Size(width ?? double.infinity, height),
              )
            : OutlinedButton.styleFrom(
                backgroundColor: backgroundColor ?? Colors.transparent,
                foregroundColor: textColor ?? theme.colorScheme.primary,
                side: BorderSide(
                  color: isDisabled
                      ? theme.colorScheme.outline.withOpacity(0.3)
                      : theme.colorScheme.primary,
                  width: 1.5,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: Size(width ?? double.infinity, height),
              ));

    Widget buttonChild;

    if (isLoading) {
      buttonChild = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                isPrimary
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Please wait...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isPrimary
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary,
            ),
          ),
        ],
      );
    } else {
      buttonChild = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 20,
              color: isPrimary
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isPrimary
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary,
            ),
          ),
        ],
      );
    }

    if (isPrimary) {
      return ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: buttonStyle,
        child: buttonChild,
      );
    } else {
      return OutlinedButton(
        onPressed: isDisabled ? null : onPressed,
        style: buttonStyle,
        child: buttonChild,
      );
    }
  }
}

// Helper widget for common button patterns
class PrimaryButton extends LoadingButton {
  const PrimaryButton({
    Key? key,
    required VoidCallback? onPressed,
    required String label,
    bool isLoading = false,
    IconData? icon,
    double? width,
    double height = 56,
  }) : super(
          key: key,
          onPressed: onPressed,
          label: label,
          isLoading: isLoading,
          icon: icon,
          width: width,
          height: height,
          isPrimary: true,
        );
}

class SecondaryButton extends LoadingButton {
  const SecondaryButton({
    Key? key,
    required VoidCallback? onPressed,
    required String label,
    bool isLoading = false,
    IconData? icon,
    double? width,
    double height = 56,
  }) : super(
          key: key,
          onPressed: onPressed,
          label: label,
          isLoading: isLoading,
          icon: icon,
          width: width,
          height: height,
          isPrimary: false,
        );
}
