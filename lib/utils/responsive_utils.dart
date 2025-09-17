import 'package:flutter/material.dart';

/// Responsive utilities for handling different screen sizes and orientations
class ResponsiveUtils {
  /// Screen size breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;

  /// Text scaling breakpoints for better readability
  static const double smallTextBreakpoint = 350;
  static const double largeTextBreakpoint = 800;

  /// Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get text scale factor to ensure readability
  static double getTextScaleFactor(BuildContext context) {
    final width = getScreenWidth(context);
    if (width < smallTextBreakpoint) {
      return 0.85; // Smaller text on very small screens
    } else if (width > largeTextBreakpoint) {
      return 1.15; // Larger text on bigger screens
    }
    return 1.0; // Default scaling
  }

  /// Check if the screen is mobile size
  static bool isMobile(BuildContext context) {
    return getScreenWidth(context) < mobileBreakpoint;
  }

  /// Check if the screen is tablet size
  static bool isTablet(BuildContext context) {
    final width = getScreenWidth(context);
    return width >= mobileBreakpoint && width < desktopBreakpoint;
  }

  /// Check if the screen is desktop size
  static bool isDesktop(BuildContext context) {
    return getScreenWidth(context) >= desktopBreakpoint;
  }

  /// Check if the device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if the device is in portrait mode
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Get responsive padding based on screen size
  static EdgeInsets getResponsivePadding(
    BuildContext context, {
    double? mobile,
    double? tablet,
    double? desktop,
  }) {
    final defaultMobile = mobile ?? 16.0;
    final defaultTablet = tablet ?? 24.0;
    final defaultDesktop = desktop ?? 32.0;

    if (isMobile(context)) {
      return EdgeInsets.all(defaultMobile);
    } else if (isTablet(context)) {
      return EdgeInsets.all(defaultTablet);
    } else {
      return EdgeInsets.all(defaultDesktop);
    }
  }

  /// Get responsive font size based on screen width
  static double getResponsiveFontSize(
    BuildContext context,
    double baseFontSize,
  ) {
    final width = getScreenWidth(context);
    final scaleFactor = getTextScaleFactor(context);

    if (width < smallTextBreakpoint) {
      return (baseFontSize * 0.9 * scaleFactor).clamp(12.0, 100.0);
    } else if (width > largeTextBreakpoint) {
      return (baseFontSize * 1.1 * scaleFactor).clamp(12.0, 100.0);
    }
    return (baseFontSize * scaleFactor).clamp(12.0, 100.0);
  }

  /// Get responsive spacing based on screen size
  static double getResponsiveSpacing(
    BuildContext context, {
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return desktop;
    }
  }

  /// Get responsive card elevation based on screen size
  static double getResponsiveElevation(
    BuildContext context, {
    double mobile = 2.0,
    double tablet = 4.0,
    double desktop = 6.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return desktop;
    }
  }

  /// Get responsive border radius
  static BorderRadius getResponsiveBorderRadius(
    BuildContext context, {
    double mobile = 12.0,
    double tablet = 16.0,
    double desktop = 20.0,
  }) {
    if (isMobile(context)) {
      return BorderRadius.circular(mobile);
    } else if (isTablet(context)) {
      return BorderRadius.circular(tablet);
    } else {
      return BorderRadius.circular(desktop);
    }
  }

  /// Get responsive icon size
  static double getResponsiveIconSize(BuildContext context, double baseSize) {
    final width = getScreenWidth(context);

    if (width < smallTextBreakpoint) {
      return (baseSize * 0.9).clamp(16.0, 100.0);
    } else if (width > largeTextBreakpoint) {
      return (baseSize * 1.1).clamp(16.0, 100.0);
    }
    return baseSize.clamp(16.0, 100.0);
  }

  /// Get responsive button height
  static double getResponsiveButtonHeight(
    BuildContext context, {
    double mobile = 48.0,
    double tablet = 52.0,
    double desktop = 56.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return desktop;
    }
  }

  /// Get responsive maximum width for content
  static double getMaxContentWidth(
    BuildContext context, {
    double mobile = double.infinity,
    double tablet = 600.0,
    double desktop = 800.0,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return desktop;
    }
  }

  /// Helper to create responsive text style
  static TextStyle? getResponsiveTextStyle(
    BuildContext context,
    TextStyle? baseStyle,
  ) {
    if (baseStyle == null) return null;

    final responsiveFontSize = baseStyle.fontSize != null
        ? getResponsiveFontSize(context, baseStyle.fontSize!)
        : null;

    return baseStyle.copyWith(fontSize: responsiveFontSize);
  }

  /// Get responsive columns for grid layouts
  static int getResponsiveColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return desktop;
    }
  }

  /// Safe area padding consideration
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Get available screen height minus safe areas
  static double getAvailableHeight(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom;
  }

  /// Check if text needs to wrap based on available width
  static bool shouldWrapText(
    BuildContext context,
    String text,
    TextStyle? style,
    double maxWidth,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    return textPainter.width > maxWidth;
  }

  /// Get responsive aspect ratio for containers
  static double getResponsiveAspectRatio(
    BuildContext context, {
    double mobile = 16 / 9,
    double tablet = 4 / 3,
    double desktop = 16 / 10,
  }) {
    if (isMobile(context)) {
      return mobile;
    } else if (isTablet(context)) {
      return tablet;
    } else {
      return desktop;
    }
  }
}

/// Extension on BuildContext for easier access to responsive utilities
extension ResponsiveExtension on BuildContext {
  bool get isMobile => ResponsiveUtils.isMobile(this);
  bool get isTablet => ResponsiveUtils.isTablet(this);
  bool get isDesktop => ResponsiveUtils.isDesktop(this);
  bool get isLandscape => ResponsiveUtils.isLandscape(this);
  bool get isPortrait => ResponsiveUtils.isPortrait(this);

  double get screenWidth => ResponsiveUtils.getScreenWidth(this);
  double get screenHeight => ResponsiveUtils.getScreenHeight(this);
  double get availableHeight => ResponsiveUtils.getAvailableHeight(this);
  double get textScaleFactor => ResponsiveUtils.getTextScaleFactor(this);

  EdgeInsets get safeAreaPadding => ResponsiveUtils.getSafeAreaPadding(this);

  double responsiveFontSize(double baseFontSize) =>
      ResponsiveUtils.getResponsiveFontSize(this, baseFontSize);

  double responsiveIconSize(double baseSize) =>
      ResponsiveUtils.getResponsiveIconSize(this, baseSize);

  EdgeInsets responsivePadding({
    double? mobile,
    double? tablet,
    double? desktop,
  }) => ResponsiveUtils.getResponsivePadding(
    this,
    mobile: mobile,
    tablet: tablet,
    desktop: desktop,
  );

  double responsiveSpacing({
    double mobile = 8.0,
    double tablet = 12.0,
    double desktop = 16.0,
  }) => ResponsiveUtils.getResponsiveSpacing(
    this,
    mobile: mobile,
    tablet: tablet,
    desktop: desktop,
  );

  BorderRadius responsiveBorderRadius({
    double mobile = 12.0,
    double tablet = 16.0,
    double desktop = 20.0,
  }) => ResponsiveUtils.getResponsiveBorderRadius(
    this,
    mobile: mobile,
    tablet: tablet,
    desktop: desktop,
  );

  double responsiveButtonHeight({
    double mobile = 48.0,
    double tablet = 52.0,
    double desktop = 56.0,
  }) => ResponsiveUtils.getResponsiveButtonHeight(
    this,
    mobile: mobile,
    tablet: tablet,
    desktop: desktop,
  );

  TextStyle? responsiveTextStyle(TextStyle? baseStyle) =>
      ResponsiveUtils.getResponsiveTextStyle(this, baseStyle);
}
