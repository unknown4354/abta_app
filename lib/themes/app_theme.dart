import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Enhanced color palette with Material 3 compliance and accessibility considerations
class AppColors {
  // Brand Colors - Enhanced with tonal variations
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color primaryBlueDark = Color(0xFF1565C0);
  static const Color primaryBlueLight = Color(0xFF64B5F6);
  static const Color secondaryBlue = Color(0xFF03A9F4);
  static const Color secondaryBlueDark = Color(0xFF0288D1);
  static const Color secondaryBlueLight = Color(0xFF4FC3F7);
  static const Color accent = Color(0xFF4CAF50);
  static const Color accentDark = Color(0xFF388E3C);
  static const Color accentLight = Color(0xFF81C784);

  // Extended Neutral Palette
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey25 = Color(0xFFFCFCFC);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey850 = Color(0xFF303030);
  static const Color grey900 = Color(0xFF212121);
  static const Color grey950 = Color(0xFF0D0D0D);

  // Dark Theme Enhanced Colors
  static const Color darkBackground = Color(0xFF0F0F0F);
  static const Color darkBackgroundSecondary = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1A1A1A);
  static const Color darkSurfaceSecondary = Color(0xFF1E1E1E);
  static const Color darkSurfaceVariant = Color(0xFF2D2D2D);
  static const Color darkSurfaceContainer = Color(0xFF242424);
  static const Color darkOutline = Color(0xFF938F99);
  static const Color darkOutlineVariant = Color(0xFF49454F);

  // Status Colors - Enhanced with better accessibility
  static const Color error = Color(0xFFE53E3E);
  static const Color errorDark = Color(0xFFFC8181);
  static const Color errorContainer = Color(0xFFFFEBEE);
  static const Color errorContainerDark = Color(0xFF93000A);

  static const Color warning = Color(0xFFED8936);
  static const Color warningDark = Color(0xFFFBB040);
  static const Color warningContainer = Color(0xFFFFF7ED);
  static const Color warningContainerDark = Color(0xFF7C2D12);

  static const Color success = Color(0xFF38A169);
  static const Color successDark = Color(0xFF68D391);
  static const Color successContainer = Color(0xFFF0FDF4);
  static const Color successContainerDark = Color(0xFF052E16);

  static const Color info = Color(0xFF3182CE);
  static const Color infoDark = Color(0xFF63B3ED);
  static const Color infoContainer = Color(0xFFEBF8FF);
  static const Color infoContainerDark = Color(0xFF0C4A6E);

  // Semantic Colors
  static const Color transparent = Colors.transparent;
  static const Color shadow = Color(0x1A000000);
  static const Color shadowDark = Color(0x40000000);
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x60000000);
  static const Color scrim = Color(0x60000000);

  // Modern Role-Based Colors - Clean and Contemporary
  static const Color driverPrimary = Color(0xFF3B82F6); // Modern blue
  static const Color driverSecondary = Color(0xFF1E40AF); // Deeper blue
  static const Color driverAccent = Color(0xFFDDEAFE); // Light blue background
  static const Color driverGradient1 = Color(0xFF60A5FA); // Light blue gradient
  static const Color driverGradient2 =
      Color(0xFF2563EB); // Medium blue gradient

  // Dark theme variants for driver colors
  static const Color driverPrimaryDark =
      Color(0xFF60A5FA); // Lighter blue for dark mode
  static const Color driverSecondaryDark =
      Color(0xFF3B82F6); // Medium blue for dark mode
  static const Color driverAccentDark =
      Color(0xFF1E3A8A); // Dark blue background for dark mode
  static const Color driverGradient1Dark =
      Color(0xFF93C5FD); // Very light blue gradient for dark
  static const Color driverGradient2Dark =
      Color(0xFF60A5FA); // Light blue gradient for dark

  static const Color fleetOwnerPrimary = Color(0xFF059669); // Modern teal
  static const Color fleetOwnerSecondary = Color(0xFF047857); // Deeper teal
  static const Color fleetOwnerAccent =
      Color(0xFFD1FAE5); // Light teal background
  static const Color fleetOwnerGradient1 =
      Color(0xFF34D399); // Light teal gradient
  static const Color fleetOwnerGradient2 =
      Color(0xFF10B981); // Medium teal gradient

  // Dark theme variants for fleet owner colors
  static const Color fleetOwnerPrimaryDark =
      Color(0xFF34D399); // Lighter teal for dark mode
  static const Color fleetOwnerSecondaryDark =
      Color(0xFF10B981); // Medium teal for dark mode
  static const Color fleetOwnerAccentDark =
      Color(0xFF064E3B); // Dark teal background for dark mode
  static const Color fleetOwnerGradient1Dark =
      Color(0xFF6EE7B7); // Very light teal gradient for dark
  static const Color fleetOwnerGradient2Dark =
      Color(0xFF34D399); // Light teal gradient for dark

  static const Color brokerPrimary = Color(0xFF7C3AED); // Modern purple
  static const Color brokerSecondary = Color(0xFF6D28D9); // Deeper purple
  static const Color brokerAccent =
      Color(0xFFE9D5FF); // Light purple background
  static const Color brokerGradient1 =
      Color(0xFF8B5CF6); // Light purple gradient
  static const Color brokerGradient2 =
      Color(0xFF7C3AED); // Medium purple gradient

  // Dark theme variants for broker colors
  static const Color brokerPrimaryDark =
      Color(0xFFA78BFA); // Lighter purple for dark mode
  static const Color brokerSecondaryDark =
      Color(0xFF8B5CF6); // Medium purple for dark mode
  static const Color brokerAccentDark =
      Color(0xFF581C87); // Dark purple background for dark mode
  static const Color brokerGradient1Dark =
      Color(0xFFC4B5FD); // Very light purple gradient for dark
  static const Color brokerGradient2Dark =
      Color(0xFFA78BFA); // Light purple gradient for dark

  static const Color transporterPrimary = Color(0xFFDC2626); // Modern red
  static const Color transporterSecondary = Color(0xFFB91C1C); // Deeper red
  static const Color transporterAccent =
      Color(0xFFFFE5E5); // Light red background
  static const Color transporterGradient1 =
      Color(0xFFEF4444); // Light red gradient
  static const Color transporterGradient2 =
      Color(0xFFDC2626); // Medium red gradient

  // Dark theme variants for transporter colors
  static const Color transporterPrimaryDark =
      Color(0xFFF87171); // Lighter red for dark mode
  static const Color transporterSecondaryDark =
      Color(0xFFEF4444); // Medium red for dark mode
  static const Color transporterAccentDark =
      Color(0xFF7F1D1D); // Dark red background for dark mode
  static const Color transporterGradient1Dark =
      Color(0xFFFCA5A5); // Very light red gradient for dark
  static const Color transporterGradient2Dark =
      Color(0xFFF87171); // Light red gradient for dark

  // Modern Action Colors
  static const Color callAction = Color(0xFF059669); // Clean green for call
  static const Color whatsappAction = Color(0xFF25D366); // WhatsApp green
  static const Color messageAction = Color(0xFF3B82F6); // Blue for message
  static const Color shareAction = Color(0xFF6B7280); // Gray for share
  static const Color favoriteAction = Color(0xFFEF4444); // Red for favorite

  // Dark theme variants for action colors
  static const Color callActionDark =
      Color(0xFF34D399); // Lighter green for dark mode
  static const Color whatsappActionDark =
      Color(0xFF25D366); // WhatsApp green (same)
  static const Color messageActionDark =
      Color(0xFF60A5FA); // Lighter blue for dark mode
  static const Color shareActionDark =
      Color(0xFF9CA3AF); // Lighter gray for dark mode
  static const Color favoriteActionDark =
      Color(0xFFF87171); // Lighter red for dark mode

  // Modern Rating Colors
  static const Color ratingGold = Color(0xFFF59E0B); // Modern gold for stars
  static const Color ratingBackground =
      Color(0xFFFEF3C7); // Light gold background

  // Dark theme variants for rating colors
  static const Color ratingGoldDark =
      Color(0xFFFBBF24); // Lighter gold for dark mode
  static const Color ratingBackgroundDark =
      Color(0xFF78350F); // Dark gold background for dark mode

  // Interactive Colors
  static const Color focus = Color(0x1F2196F3);
  static const Color focusDark = Color(0x2F90CAF9);
  static const Color hover = Color(0x0A000000);
  static const Color hoverDark = Color(0x14FFFFFF);
  static const Color pressed = Color(0x14000000);
  static const Color pressedDark = Color(0x1FFFFFFF);
  static const Color selected = Color(0x1F2196F3);
  static const Color selectedDark = Color(0x2F90CAF9);
  static const Color disabled = Color(0x61000000);
  static const Color disabledDark = Color(0x61FFFFFF);
}

/// Enhanced text styles with improved typography and Material 3 compliance
class AppTextStyles {
  // Font family
  static const String fontFamily = 'Roboto';

  // Display Styles - Enhanced with better line heights
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 57,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.25,
    height: 1.12,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.16,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.22,
  );

  // Headline Styles - Enhanced variations
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.25,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.29,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.33,
  );

  // Title Styles - Enhanced with better weights
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.27,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.15,
    height: 1.5,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.43,
  );

  // Body Styles - Enhanced readability
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.43,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
  );

  // Label Styles - Enhanced for UI elements
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.43,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.33,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.45,
  );

  // Additional Text Styles for specific use cases
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.33,
  );

  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    height: 1.6,
  );

  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.25,
    height: 1.43,
  );
}

/// Enhanced theme configuration with extensive customization options
class AppTheme {
  AppTheme._();

  /// Enhanced Light Theme with Material 3 compliance
  static ThemeData get lightTheme {
    const ColorScheme colorScheme = ColorScheme.light(
      brightness: Brightness.light,

      // Primary colors
      primary: AppColors.primaryBlue,
      onPrimary: AppColors.white,
      primaryContainer: Color(0xFFE3F2FD),
      onPrimaryContainer: Color(0xFF0D47A1),

      // Secondary colors
      secondary: AppColors.secondaryBlue,
      onSecondary: AppColors.white,
      secondaryContainer: Color(0xFFE1F5FE),
      onSecondaryContainer: Color(0xFF01579B),

      // Tertiary colors
      tertiary: AppColors.accent,
      onTertiary: AppColors.white,
      tertiaryContainer: Color(0xFFE8F5E8),
      onTertiaryContainer: Color(0xFF1B5E20),

      // Error colors
      error: AppColors.error,
      onError: AppColors.white,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: Color(0xFFB71C1C),

      // Background and Surface
      background: AppColors.white,
      onBackground: AppColors.grey900,
      surface: AppColors.white,
      onSurface: AppColors.grey900,
      surfaceVariant: AppColors.grey50,
      onSurfaceVariant: AppColors.grey700,

      // Additional surface colors
      surfaceTint: AppColors.primaryBlue,

      // Outline colors
      outline: AppColors.grey400,
      outlineVariant: AppColors.grey300,

      // Other colors
      shadow: AppColors.shadow,
      scrim: AppColors.black,
      inverseSurface: AppColors.grey800,
      onInverseSurface: AppColors.grey100,
      inversePrimary: Color(0xFF90CAF9),
    );

    return _buildThemeData(colorScheme, Brightness.light);
  }

  /// Enhanced Dark Theme with improved contrast and accessibility
  static ThemeData get darkTheme {
    const ColorScheme colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,

      // Primary colors - adjusted for dark theme visibility
      primary: Color(0xFF90CAF9),
      onPrimary: Color(0xFF003C71),
      primaryContainer: Color(0xFF00589C),
      onPrimaryContainer: Color(0xFFCCE7FF),

      // Secondary colors
      secondary: Color(0xFF4FC3F7),
      onSecondary: Color(0xFF003A59),
      secondaryContainer: Color(0xFF005780),
      onSecondaryContainer: Color(0xFFB8E7FF),

      // Tertiary colors
      tertiary: Color(0xFF81C784),
      onTertiary: Color(0xFF003A00),
      tertiaryContainer: Color(0xFF005200),
      onTertiaryContainer: Color(0xFF9CFF9F),

      // Error colors
      error: AppColors.errorDark,
      onError: Color(0xFF690005),
      errorContainer: AppColors.errorContainerDark,
      onErrorContainer: Color(0xFFFFDAD6),

      // Background and Surface - enhanced for better contrast
      background: AppColors.darkBackground,
      onBackground: Color(0xFFE6E6E6),
      surface: AppColors.darkSurface,
      onSurface: Color(0xFFE6E6E6),
      surfaceVariant: AppColors.darkSurfaceVariant,
      onSurfaceVariant: Color(0xFFC7C5D0),

      // Additional surface colors
      surfaceTint: Color(0xFF90CAF9),

      // Outline colors
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineVariant,

      // Other colors
      shadow: AppColors.shadowDark,
      scrim: AppColors.black,
      inverseSurface: Color(0xFFE6E6E6),
      onInverseSurface: Color(0xFF313131),
      inversePrimary: AppColors.primaryBlue,
    );

    return _buildThemeData(colorScheme, Brightness.dark);
  }

  /// Build theme data with comprehensive component themes
  static ThemeData _buildThemeData(
      ColorScheme colorScheme, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      fontFamily: AppTextStyles.fontFamily,

      // Visual Density
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // AppBar Theme - Enhanced
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: colorScheme.shadow,
        titleTextStyle: AppTextStyles.titleLarge.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: false,
        titleSpacing: 16,
        toolbarHeight: 64,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: brightness,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: colorScheme.surface,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarDividerColor: colorScheme.outlineVariant,
        ),
        actionsIconTheme: IconThemeData(
          color: colorScheme.onSurface,
          size: 24,
        ),
        iconTheme: IconThemeData(
          color: colorScheme.onSurface,
          size: 24,
        ),
      ),

      // Card Theme - Enhanced with better elevation
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
        elevation: isDark ? 2 : 1,
        shadowColor: colorScheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.all(8),
      ),

      // Button Themes - Comprehensive styling
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.onSurface.withOpacity(0.12),
          disabledForegroundColor: colorScheme.onSurface.withOpacity(0.38),
          elevation: isDark ? 2 : 1,
          shadowColor: colorScheme.shadow,
          surfaceTintColor: colorScheme.surfaceTint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          minimumSize: const Size(64, 48),
          textStyle: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.onSurface.withOpacity(0.12),
          disabledForegroundColor: colorScheme.onSurface.withOpacity(0.38),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          minimumSize: const Size(64, 48),
          textStyle: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: colorScheme.onSurface.withOpacity(0.38),
          side: BorderSide(
            color: colorScheme.outline,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          minimumSize: const Size(64, 48),
          textStyle: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: colorScheme.onSurface.withOpacity(0.38),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          minimumSize: const Size(64, 40),
          textStyle: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          disabledForegroundColor: colorScheme.onSurface.withOpacity(0.38),
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(48, 48),
        ),
      ),

      // Floating Action Button - Enhanced
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: isDark ? 4 : 6,
        focusElevation: isDark ? 6 : 8,
        hoverElevation: isDark ? 6 : 8,
        highlightElevation: isDark ? 8 : 12,
        disabledElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        iconSize: 24,
        smallSizeConstraints: const BoxConstraints.tightFor(
          width: 40,
          height: 40,
        ),
        largeSizeConstraints: const BoxConstraints.tightFor(
          width: 96,
          height: 96,
        ),
      ),

      // Input Decoration - Enhanced with better accessibility
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.outline,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.outline,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: 2,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: colorScheme.onSurface.withOpacity(0.12),
            width: 1,
          ),
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        floatingLabelStyle: AppTextStyles.bodySmall.copyWith(
          color: colorScheme.primary,
        ),
        helperStyle: AppTextStyles.bodySmall.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onSurfaceVariant.withOpacity(0.6),
        ),
        errorStyle: AppTextStyles.bodySmall.copyWith(
          color: colorScheme.error,
        ),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
      ),

      // Switch Theme - Enhanced
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return colorScheme.onSurface.withOpacity(0.38);
          }
          if (states.contains(MaterialState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.outline;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return colorScheme.onSurface.withOpacity(0.12);
          }
          if (states.contains(MaterialState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceVariant;
        }),
        overlayColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            if (states.contains(MaterialState.pressed)) {
              return colorScheme.primary.withOpacity(0.12);
            }
            if (states.contains(MaterialState.hovered)) {
              return colorScheme.primary.withOpacity(0.08);
            }
            if (states.contains(MaterialState.focused)) {
              return colorScheme.primary.withOpacity(0.12);
            }
          }
          if (states.contains(MaterialState.pressed)) {
            return colorScheme.onSurface.withOpacity(0.12);
          }
          if (states.contains(MaterialState.hovered)) {
            return colorScheme.onSurface.withOpacity(0.08);
          }
          if (states.contains(MaterialState.focused)) {
            return colorScheme.onSurface.withOpacity(0.12);
          }
          return null;
        }),
      ),

      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return colorScheme.onSurface.withOpacity(0.38);
          }
          if (states.contains(MaterialState.selected)) {
            return colorScheme.primary;
          }
          return null;
        }),
        checkColor: MaterialStateProperty.all(colorScheme.onPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),

      // Radio Theme
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.disabled)) {
            return colorScheme.onSurface.withOpacity(0.38);
          }
          if (states.contains(MaterialState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.onSurfaceVariant;
        }),
      ),

      // Slider Theme
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.primary.withOpacity(0.24),
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withOpacity(0.12),
        valueIndicatorColor: colorScheme.primary,
        valueIndicatorTextStyle: AppTextStyles.bodySmall.copyWith(
          color: colorScheme.onPrimary,
        ),
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.primary.withOpacity(0.24),
        circularTrackColor: colorScheme.primary.withOpacity(0.24),
      ),

      // Navigation Bar Theme - Enhanced
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        elevation: isDark ? 3 : 2,
        shadowColor: colorScheme.shadow,
        indicatorColor: colorScheme.secondaryContainer,
        iconTheme: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return IconThemeData(
              color: colorScheme.onSecondaryContainer,
              size: 24,
            );
          }
          return IconThemeData(
            color: colorScheme.onSurfaceVariant,
            size: 24,
          );
        }),
        labelTextStyle: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return AppTextStyles.labelSmall.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            );
          }
          return AppTextStyles.labelSmall.copyWith(
            color: colorScheme.onSurfaceVariant,
          );
        }),
        height: 80,
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: isDark ? 8 : 6,
        selectedLabelStyle: AppTextStyles.labelSmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.labelSmall,
        selectedIconTheme: const IconThemeData(size: 24),
        unselectedIconTheme: const IconThemeData(size: 24),
      ),

      // Tab Bar Theme - Enhanced
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        labelStyle: AppTextStyles.titleSmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.titleSmall,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: 3,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: colorScheme.outlineVariant,
        overlayColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.pressed)) {
            return colorScheme.primary.withOpacity(0.12);
          }
          if (states.contains(MaterialState.hovered)) {
            return colorScheme.primary.withOpacity(0.08);
          }
          if (states.contains(MaterialState.focused)) {
            return colorScheme.primary.withOpacity(0.12);
          }
          return null;
        }),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceVariant,
        deleteIconColor: colorScheme.onSurfaceVariant,
        disabledColor: colorScheme.onSurface.withOpacity(0.12),
        selectedColor: colorScheme.secondaryContainer,
        secondarySelectedColor: colorScheme.secondaryContainer,
        shadowColor: colorScheme.shadow,
        labelStyle: AppTextStyles.labelMedium.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: AppTextStyles.labelMedium.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        brightness: brightness,
        elevation: 0,
        pressElevation: 1,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        elevation: isDark ? 6 : 24,
        shadowColor: colorScheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: AppTextStyles.headlineSmall.copyWith(
          color: colorScheme.onSurface,
        ),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),

      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: isDark ? 6 : 8,
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        elevation: isDark ? 4 : 8,
        modalElevation: isDark ? 8 : 16,
        shadowColor: colorScheme.shadow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // List Tile Theme - Enhanced
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        tileColor: Colors.transparent,
        selectedTileColor: colorScheme.primaryContainer.withOpacity(0.12),
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
        titleTextStyle: AppTextStyles.bodyLarge.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        leadingAndTrailingTextStyle: AppTextStyles.labelLarge.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        dense: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enableFeedback: true,
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
        indent: 0,
        endIndent: 0,
      ),

      // Icon Theme
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
        size: 24,
        opacity: 1.0,
      ),

      primaryIconTheme: IconThemeData(
        color: colorScheme.onPrimary,
        size: 24,
        opacity: 1.0,
      ),

      // Text Theme - Comprehensive typography
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(
          color: colorScheme.onSurface,
        ),
        displayMedium: AppTextStyles.displayMedium.copyWith(
          color: colorScheme.onSurface,
        ),
        displaySmall: AppTextStyles.displaySmall.copyWith(
          color: colorScheme.onSurface,
        ),
        headlineLarge: AppTextStyles.headlineLarge.copyWith(
          color: colorScheme.onSurface,
        ),
        headlineMedium: AppTextStyles.headlineMedium.copyWith(
          color: colorScheme.onSurface,
        ),
        headlineSmall: AppTextStyles.headlineSmall.copyWith(
          color: colorScheme.onSurface,
        ),
        titleLarge: AppTextStyles.titleLarge.copyWith(
          color: colorScheme.onSurface,
        ),
        titleMedium: AppTextStyles.titleMedium.copyWith(
          color: colorScheme.onSurface,
        ),
        titleSmall: AppTextStyles.titleSmall.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(
          color: colorScheme.onSurface,
        ),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onSurface,
        ),
        bodySmall: AppTextStyles.bodySmall.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        labelLarge: AppTextStyles.labelLarge.copyWith(
          color: colorScheme.onSurface,
        ),
        labelMedium: AppTextStyles.labelMedium.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        labelSmall: AppTextStyles.labelSmall.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),

      // Primary Text Theme
      primaryTextTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge.copyWith(
          color: colorScheme.onPrimary,
        ),
        displayMedium: AppTextStyles.displayMedium.copyWith(
          color: colorScheme.onPrimary,
        ),
        displaySmall: AppTextStyles.displaySmall.copyWith(
          color: colorScheme.onPrimary,
        ),
        headlineLarge: AppTextStyles.headlineLarge.copyWith(
          color: colorScheme.onPrimary,
        ),
        headlineMedium: AppTextStyles.headlineMedium.copyWith(
          color: colorScheme.onPrimary,
        ),
        headlineSmall: AppTextStyles.headlineSmall.copyWith(
          color: colorScheme.onPrimary,
        ),
        titleLarge: AppTextStyles.titleLarge.copyWith(
          color: colorScheme.onPrimary,
        ),
        titleMedium: AppTextStyles.titleMedium.copyWith(
          color: colorScheme.onPrimary,
        ),
        titleSmall: AppTextStyles.titleSmall.copyWith(
          color: colorScheme.onPrimary,
        ),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(
          color: colorScheme.onPrimary,
        ),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(
          color: colorScheme.onPrimary,
        ),
        bodySmall: AppTextStyles.bodySmall.copyWith(
          color: colorScheme.onPrimary,
        ),
        labelLarge: AppTextStyles.labelLarge.copyWith(
          color: colorScheme.onPrimary,
        ),
        labelMedium: AppTextStyles.labelMedium.copyWith(
          color: colorScheme.onPrimary,
        ),
        labelSmall: AppTextStyles.labelSmall.copyWith(
          color: colorScheme.onPrimary,
        ),
      ),

      // Material State Properties
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),

      // Platform-specific adaptations
      platform: TargetPlatform.android, // Can be dynamically set

      // Splash color
      splashColor: colorScheme.primary.withOpacity(0.12),
      highlightColor: colorScheme.primary.withOpacity(0.08),
      hoverColor: colorScheme.onSurface.withOpacity(0.08),
      focusColor: colorScheme.primary.withOpacity(0.12),

      // Disabled color
      disabledColor: colorScheme.onSurface.withOpacity(0.38),

      // Unselected widget color
      unselectedWidgetColor: colorScheme.onSurfaceVariant,

      // Secondary header color
      secondaryHeaderColor: colorScheme.surfaceVariant,

      // Scaffold background color
      scaffoldBackgroundColor: colorScheme.background,

      // Canvas color
      canvasColor: colorScheme.surface,

      // Card color
      cardColor: colorScheme.surface,

      // Dialog background color
      dialogBackgroundColor: colorScheme.surface,

      // Indicator color
      indicatorColor: colorScheme.primary,

      // Primary color (deprecated but still used)
      primaryColor: colorScheme.primary,

      // Primary color dark (deprecated)
      primaryColorDark: colorScheme.onPrimary,

      // Primary color light (deprecated)
      primaryColorLight: colorScheme.primary,

      // Primary swatch (deprecated but required)
      primarySwatch: createMaterialColor(colorScheme.primary),

      // Shadow color
      shadowColor: colorScheme.shadow,
    );
  }

  /// Get theme-aware color based on brightness
  static Color getAdaptiveColor({
    required Color lightColor,
    required Color darkColor,
    required Brightness brightness,
  }) {
    return brightness == Brightness.dark ? darkColor : lightColor;
  }

  /// Get elevation-aware surface color
  static Color getSurfaceColor({
    required ColorScheme colorScheme,
    double elevation = 0,
  }) {
    if (colorScheme.brightness == Brightness.dark && elevation > 0) {
      // Apply elevation tint in dark mode
      final tintAlpha = (4.5 * elevation / 100).clamp(0.0, 1.0);
      return Color.alphaBlend(
        colorScheme.surfaceTint.withOpacity(tintAlpha),
        colorScheme.surface,
      );
    }
    return colorScheme.surface;
  }

  /// Create a custom color scheme for dynamic theming
  static ColorScheme createDynamicColorScheme({
    required Color seedColor,
    required Brightness brightness,
  }) {
    return ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
  }

  /// Create a MaterialColor from a Color for primarySwatch compatibility
  static MaterialColor createMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = <int, Color>{};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (double strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.value, swatch);
  }
}

/// Theme configuration class for advanced customization
class ThemeConfig {
  final double borderRadius;
  final double elevation;
  final bool useMaterial3;
  final bool enableAnimations;
  final bool useSystemFont;
  final double textScaleFactor;
  final bool reduceAnimations;
  final bool highContrast;

  const ThemeConfig({
    this.borderRadius = 12.0,
    this.elevation = 2.0,
    this.useMaterial3 = true,
    this.enableAnimations = true,
    this.useSystemFont = false,
    this.textScaleFactor = 1.0,
    this.reduceAnimations = false,
    this.highContrast = false,
  });

  ThemeConfig copyWith({
    double? borderRadius,
    double? elevation,
    bool? useMaterial3,
    bool? enableAnimations,
    bool? useSystemFont,
    double? textScaleFactor,
    bool? reduceAnimations,
    bool? highContrast,
  }) {
    return ThemeConfig(
      borderRadius: borderRadius ?? this.borderRadius,
      elevation: elevation ?? this.elevation,
      useMaterial3: useMaterial3 ?? this.useMaterial3,
      enableAnimations: enableAnimations ?? this.enableAnimations,
      useSystemFont: useSystemFont ?? this.useSystemFont,
      textScaleFactor: textScaleFactor ?? this.textScaleFactor,
      reduceAnimations: reduceAnimations ?? this.reduceAnimations,
      highContrast: highContrast ?? this.highContrast,
    );
  }
}
