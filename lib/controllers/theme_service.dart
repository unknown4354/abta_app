import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'theme_controller.dart';
import '../themes/app_theme.dart';

/// Enhanced static service class for comprehensive theme management
/// This provides a convenient API for accessing all theme-related functionality
/// throughout the app without having to inject the ThemeController
class ThemeService {
  // Private constructor to prevent instantiation
  ThemeService._();

  /// Get the theme controller instance
  static ThemeController get _controller => Get.find<ThemeController>();

  /// Quick access to theme state
  static bool get isDarkMode => _controller.isDarkMode;
  static bool get followSystemTheme => _controller.followSystemTheme;
  static ThemeMode get themeMode => _controller.themeMode;
  static AppThemeMode get appThemeMode => _controller.appThemeMode;
  static bool get isInitialized => _controller.isInitialized;

  /// Enhanced accessibility getters
  static bool get highContrastEnabled => _controller.highContrastEnabled;
  static double get textScaleFactor => _controller.textScaleFactor;
  static bool get reducedMotionEnabled => _controller.reducedMotionEnabled;
  static bool get themeTransitionEnabled => _controller.themeTransitionEnabled;

  /// Dynamic theming getters
  static bool get dynamicColorEnabled => _controller.dynamicColorEnabled;
  static Color get customSeedColor => _controller.customSeedColor;

  /// Theme data access
  static ThemeData get currentTheme => Get.theme;
  static ColorScheme get colorScheme => _controller.colorScheme;
  static TextTheme get textTheme => _controller.textTheme;
  static ThemeData get lightTheme => _controller.lightTheme;
  static ThemeData get darkTheme => _controller.darkTheme;

  /// Theme information
  static String get currentThemeDescription =>
      _controller.currentThemeDescription;
  static String get detailedThemeInfo => _controller.detailedThemeInfo;
  static String get themeChangeReason => _controller.themeChangeReason;
  static int get themeChangeCount => _controller.themeChangeCount;

  /// Theme control methods - Core functionality
  static Future<void> toggleTheme() => _controller.toggleTheme();
  static Future<void> setThemeMode(ThemeMode mode) =>
      _controller.setThemeMode(mode);
  static Future<void> setFollowSystemTheme(bool follow) =>
      _controller.setFollowSystemTheme(follow);
  static Future<void> setAppThemeMode(AppThemeMode mode) =>
      _controller.setAppThemeMode(mode);
  static Future<void> setAutoThemeTimes({
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) =>
      _controller.setAutoThemeTimes(startTime: startTime, endTime: endTime);
  static Future<void> setThemeTransitionEnabled(bool enabled) =>
      _controller.setThemeTransitionEnabled(enabled);

  /// Enhanced theme control methods - Accessibility
  static Future<void> setHighContrastEnabled(bool enabled) =>
      _controller.setHighContrastEnabled(enabled);
  static Future<void> setTextScaleFactor(double factor) =>
      _controller.setTextScaleFactor(factor);
  static Future<void> setReducedMotionEnabled(bool enabled) =>
      _controller.setReducedMotionEnabled(enabled);

  /// Enhanced theme control methods - Dynamic colors
  static Future<void> setDynamicColorEnabled(bool enabled) =>
      _controller.setDynamicColorEnabled(enabled);
  static Future<void> setCustomSeedColor(Color color) =>
      _controller.setCustomSeedColor(color);

  /// Advanced theme management
  static Future<void> resetToDefaults() => _controller.resetToDefaults();
  static Map<String, dynamic> exportThemeSettings() =>
      _controller.exportThemeSettings();
  static Future<bool> importThemeSettings(Map<String, dynamic> settings) =>
      _controller.importThemeSettings(settings);

  /// Theme options for UI
  static List<Map<String, dynamic>> get themeOptions =>
      _controller.themeOptions;
  static List<Map<String, dynamic>> get accessibilityOptions =>
      _controller.accessibilityOptions;

  /// Core Material 3 colors with enhanced accessibility support
  static Color get primaryColor => colorScheme.primary;
  static Color get onPrimaryColor => colorScheme.onPrimary;
  static Color get primaryContainerColor => colorScheme.primaryContainer;
  static Color get onPrimaryContainerColor => colorScheme.onPrimaryContainer;

  static Color get secondaryColor => colorScheme.secondary;
  static Color get onSecondaryColor => colorScheme.onSecondary;
  static Color get secondaryContainerColor => colorScheme.secondaryContainer;
  static Color get onSecondaryContainerColor =>
      colorScheme.onSecondaryContainer;

  static Color get tertiaryColor => colorScheme.tertiary;
  static Color get onTertiaryColor => colorScheme.onTertiary;
  static Color get tertiaryContainerColor => colorScheme.tertiaryContainer;
  static Color get onTertiaryContainerColor => colorScheme.onTertiaryContainer;

  static Color get errorColor => colorScheme.error;
  static Color get onErrorColor => colorScheme.onError;
  static Color get errorContainerColor => colorScheme.errorContainer;
  static Color get onErrorContainerColor => colorScheme.onErrorContainer;

  static Color get backgroundColor => colorScheme.background;
  static Color get onBackgroundColor => colorScheme.onBackground;
  static Color get surfaceColor => colorScheme.surface;
  static Color get onSurfaceColor => colorScheme.onSurface;
  static Color get surfaceVariantColor => colorScheme.surfaceVariant;
  static Color get onSurfaceVariantColor => colorScheme.onSurfaceVariant;

  static Color get outlineColor => colorScheme.outline;
  static Color get outlineVariantColor => colorScheme.outlineVariant;
  static Color get shadowColor => colorScheme.shadow;
  static Color get scrimColor => colorScheme.scrim;

  static Color get inverseSurfaceColor => colorScheme.inverseSurface;
  static Color get onInverseSurfaceColor => colorScheme.onInverseSurface;
  static Color get inversePrimaryColor => colorScheme.inversePrimary;

  /// Alias methods for backward compatibility
  static Color get surfaceVariant => surfaceVariantColor;
  static Color get onSurfaceVariant => onSurfaceVariantColor;
  static Color get outline => outlineColor;
  static Color get outlineVariant => outlineVariantColor;

  /// Additional aliases for theme demo screens
  static Color get primaryContainer => primaryContainerColor;
  static Color get onPrimaryContainer => onPrimaryContainerColor;
  static Color get secondaryContainer => secondaryContainerColor;
  static Color get onSecondaryContainer => onSecondaryContainerColor;
  static Color get tertiaryContainer => tertiaryContainerColor;
  static Color get onTertiaryContainer => onTertiaryContainerColor;
  static Color get errorContainer => errorContainerColor;
  static Color get onErrorContainer => onErrorContainerColor;

  /// Enhanced semantic colors with theme awareness
  static Color get successColor => _controller.successColor;
  static Color get warningColor => _controller.warningColor;
  static Color get infoColor => _controller.infoColor;

  static Color get successContainerColor => getThemedColor(
        lightColor: AppColors.successContainer,
        darkColor: AppColors.successContainerDark,
      );

  static Color get warningContainerColor => getThemedColor(
        lightColor: AppColors.warningContainer,
        darkColor: AppColors.warningContainerDark,
      );

  static Color get infoContainerColor => getThemedColor(
        lightColor: AppColors.infoContainer,
        darkColor: AppColors.infoContainerDark,
      );

  /// Enhanced text styles with accessibility support
  static TextStyle get displayLarge => textTheme.displayLarge!.copyWith(
        fontSize: textTheme.displayLarge!.fontSize! * textScaleFactor,
      );
  static TextStyle get displayMedium => textTheme.displayMedium!.copyWith(
        fontSize: textTheme.displayMedium!.fontSize! * textScaleFactor,
      );
  static TextStyle get displaySmall => textTheme.displaySmall!.copyWith(
        fontSize: textTheme.displaySmall!.fontSize! * textScaleFactor,
      );

  static TextStyle get headlineLarge => textTheme.headlineLarge!.copyWith(
        fontSize: textTheme.headlineLarge!.fontSize! * textScaleFactor,
      );
  static TextStyle get headlineMedium => textTheme.headlineMedium!.copyWith(
        fontSize: textTheme.headlineMedium!.fontSize! * textScaleFactor,
      );
  static TextStyle get headlineSmall => textTheme.headlineSmall!.copyWith(
        fontSize: textTheme.headlineSmall!.fontSize! * textScaleFactor,
      );

  static TextStyle get titleLarge => textTheme.titleLarge!.copyWith(
        fontSize: textTheme.titleLarge!.fontSize! * textScaleFactor,
      );
  static TextStyle get titleMedium => textTheme.titleMedium!.copyWith(
        fontSize: textTheme.titleMedium!.fontSize! * textScaleFactor,
      );
  static TextStyle get titleSmall => textTheme.titleSmall!.copyWith(
        fontSize: textTheme.titleSmall!.fontSize! * textScaleFactor,
      );

  static TextStyle get bodyLarge => textTheme.bodyLarge!.copyWith(
        fontSize: textTheme.bodyLarge!.fontSize! * textScaleFactor,
      );
  static TextStyle get bodyMedium => textTheme.bodyMedium!.copyWith(
        fontSize: textTheme.bodyMedium!.fontSize! * textScaleFactor,
      );
  static TextStyle get bodySmall => textTheme.bodySmall!.copyWith(
        fontSize: textTheme.bodySmall!.fontSize! * textScaleFactor,
      );

  static TextStyle get labelLarge => textTheme.labelLarge!.copyWith(
        fontSize: textTheme.labelLarge!.fontSize! * textScaleFactor,
      );
  static TextStyle get labelMedium => textTheme.labelMedium!.copyWith(
        fontSize: textTheme.labelMedium!.fontSize! * textScaleFactor,
      );
  static TextStyle get labelSmall => textTheme.labelSmall!.copyWith(
        fontSize: textTheme.labelSmall!.fontSize! * textScaleFactor,
      );

  /// Helper methods for theme-aware styling
  static Color getThemedColor({
    required Color lightColor,
    required Color darkColor,
  }) =>
      _controller.getThemedColor(
        lightColor: lightColor,
        darkColor: darkColor,
      );

  static IconData getThemedIcon({
    required IconData lightIcon,
    required IconData darkIcon,
  }) =>
      _controller.getThemedIcon(
        lightIcon: lightIcon,
        darkIcon: darkIcon,
      );

  static TextStyle getThemedTextStyle(TextStyle baseStyle) =>
      _controller.getThemedTextStyle(baseStyle);

  /// Get elevation-aware surface color
  static Color getSurfaceColor({double elevation = 0}) =>
      _controller.getSurfaceColor(elevation: elevation);

  /// Brand colors from AppColors with theme awareness
  static Color get brandPrimary => AppColors.primaryBlue;
  static Color get brandPrimaryDark => AppColors.primaryBlueDark;
  static Color get brandPrimaryLight => AppColors.primaryBlueLight;
  static Color get brandSecondary => AppColors.secondaryBlue;
  static Color get brandSecondaryDark => AppColors.secondaryBlueDark;
  static Color get brandSecondaryLight => AppColors.secondaryBlueLight;
  static Color get brandAccent => AppColors.accent;
  static Color get brandAccentDark => AppColors.accentDark;
  static Color get brandAccentLight => AppColors.accentLight;

  /// Interactive state colors with theme awareness
  static Color get focusColor => getThemedColor(
        lightColor: AppColors.focus,
        darkColor: AppColors.focusDark,
      );

  static Color get hoverColor => getThemedColor(
        lightColor: AppColors.hover,
        darkColor: AppColors.hoverDark,
      );

  static Color get pressedColor => getThemedColor(
        lightColor: AppColors.pressed,
        darkColor: AppColors.pressedDark,
      );

  static Color get selectedColor => getThemedColor(
        lightColor: AppColors.selected,
        darkColor: AppColors.selectedDark,
      );

  static Color get disabledColor => getThemedColor(
        lightColor: AppColors.disabled,
        darkColor: AppColors.disabledDark,
      );

  /// Enhanced utility methods
  static Color get iconColor => onSurfaceVariantColor;
  static Color get dividerColor => outlineVariantColor;
  static Color get cardColor => getSurfaceColor(elevation: 1.0);
  static Color get appBarColor => surfaceColor;
  static Color get bottomNavColor => surfaceColor;
  static Color get textColor => onSurfaceColor;

  /// System UI overlay style with enhanced platform support
  static SystemUiOverlayStyle get systemOverlayStyle =>
      _controller.systemOverlayStyle;

  /// Check accessibility features
  static bool get isHighContrast => highContrastEnabled;
  static bool get isLargeText => textScaleFactor > 1.3;
  static bool get isReducedMotion => reducedMotionEnabled;

  /// Color manipulation utilities
  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight =
        hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }

  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity.clamp(0.0, 1.0));
  }

  /// Generate color variations for a given base color
  static Map<String, Color> generateColorVariations(Color baseColor) {
    return {
      'lightest': lighten(baseColor, 0.4),
      'lighter': lighten(baseColor, 0.2),
      'base': baseColor,
      'darker': darken(baseColor, 0.2),
      'darkest': darken(baseColor, 0.4),
    };
  }

  /// Get contrast ratio between two colors
  static double getContrastRatio(Color foreground, Color background) {
    final foregroundLuminance = foreground.computeLuminance();
    final backgroundLuminance = background.computeLuminance();
    final lighter = foregroundLuminance > backgroundLuminance
        ? foregroundLuminance
        : backgroundLuminance;
    final darker = foregroundLuminance > backgroundLuminance
        ? backgroundLuminance
        : foregroundLuminance;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Check if color combination meets WCAG accessibility standards
  static bool meetsAccessibilityStandards(
    Color foreground,
    Color background, {
    bool isLargeText = false,
  }) {
    final ratio = getContrastRatio(foreground, background);
    if (isLargeText) {
      return ratio >= 3.0; // WCAG AA for large text
    } else {
      return ratio >= 4.5; // WCAG AA for normal text
    }
  }

  /// Get accessible text color for a given background
  static Color getAccessibleTextColor(Color backgroundColor) {
    final whiteContrast = getContrastRatio(Colors.white, backgroundColor);
    final blackContrast = getContrastRatio(Colors.black, backgroundColor);
    return whiteContrast > blackContrast ? Colors.white : Colors.black;
  }

  /// Animation duration helpers
  static Duration get animationDuration =>
      reducedMotionEnabled ? Duration.zero : const Duration(milliseconds: 300);

  static Duration get fastAnimationDuration =>
      reducedMotionEnabled ? Duration.zero : const Duration(milliseconds: 150);

  static Duration get slowAnimationDuration =>
      reducedMotionEnabled ? Duration.zero : const Duration(milliseconds: 500);

  /// Curve helpers
  static Curve get animationCurve =>
      reducedMotionEnabled ? Curves.linear : Curves.easeInOutCubic;

  /// Platform-specific color adaptations
  static Color getPlatformAdaptiveColor({
    required Color iosColor,
    required Color androidColor,
    Color? windowsColor,
    Color? macOSColor,
    Color? linuxColor,
  }) {
    switch (Theme.of(Get.context!).platform) {
      case TargetPlatform.iOS:
        return iosColor;
      case TargetPlatform.android:
        return androidColor;
      case TargetPlatform.windows:
        return windowsColor ?? androidColor;
      case TargetPlatform.macOS:
        return macOSColor ?? iosColor;
      case TargetPlatform.linux:
        return linuxColor ?? androidColor;
      default:
        return androidColor;
    }
  }

  /// Theme debugging information
  static Map<String, dynamic> getThemeDebugInfo() {
    return {
      'current_theme': isDarkMode ? 'dark' : 'light',
      'theme_mode': appThemeMode.name,
      'follows_system': followSystemTheme,
      'high_contrast': highContrastEnabled,
      'text_scale_factor': textScaleFactor,
      'reduced_motion': reducedMotionEnabled,
      'dynamic_colors': dynamicColorEnabled,
      'custom_seed_color': customSeedColor.value.toRadixString(16),
      'theme_changes': themeChangeCount,
      'last_change_reason': themeChangeReason,
      'primary_color': primaryColor.value.toRadixString(16),
      'surface_color': surfaceColor.value.toRadixString(16),
      'brightness': colorScheme.brightness.name,
    };
  }

  /// Create a custom theme from a seed color
  static ThemeData createCustomTheme({
    required Color seedColor,
    required Brightness brightness,
  }) {
    return brightness == Brightness.light
        ? AppTheme.lightTheme.copyWith(
            colorScheme: AppTheme.createDynamicColorScheme(
              seedColor: seedColor,
              brightness: brightness,
            ),
          )
        : AppTheme.darkTheme.copyWith(
            colorScheme: AppTheme.createDynamicColorScheme(
              seedColor: seedColor,
              brightness: brightness,
            ),
          );
  }

  /// Material 3 elevation helpers
  static List<BoxShadow> getElevationShadow(double elevation) {
    if (elevation <= 0) return [];

    return [
      BoxShadow(
        color: shadowColor.withOpacity(0.3),
        blurRadius: elevation * 2,
        offset: Offset(0, elevation),
      ),
    ];
  }

  /// Get appropriate splash color for interactive elements
  static Color getSplashColor([Color? baseColor]) {
    final color = baseColor ?? primaryColor;
    return isDarkMode ? color.withOpacity(0.12) : color.withOpacity(0.08);
  }

  /// Get appropriate ripple color for interactive elements
  static Color getRippleColor([Color? baseColor]) {
    final color = baseColor ?? primaryColor;
    return isDarkMode ? color.withOpacity(0.24) : color.withOpacity(0.16);
  }
}
