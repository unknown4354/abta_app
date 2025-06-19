import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../themes/app_theme.dart';

enum AppThemeMode {
  light,
  dark,
  system,
  auto, // Custom auto mode based on time of day
}

/// Enhanced theme controller with comprehensive theme management capabilities
class ThemeController extends GetxController {
  static const String _themeKey = 'theme_mode';
  static const String _systemThemeKey = 'follow_system_theme';
  static const String _appThemeModeKey = 'app_theme_mode';
  static const String _autoThemeStartTimeKey = 'auto_theme_start_time';
  static const String _autoThemeEndTimeKey = 'auto_theme_end_time';
  static const String _themeTransitionEnabledKey = 'theme_transition_enabled';
  static const String _highContrastKey = 'high_contrast_enabled';
  static const String _textScaleFactorKey = 'text_scale_factor';
  static const String _reducedMotionKey = 'reduced_motion_enabled';
  static const String _dynamicColorKey = 'dynamic_color_enabled';
  static const String _customSeedColorKey = 'custom_seed_color';

  late final GetStorage _storage;
  Timer? _autoThemeTimer;
  Timer? _debounceTimer;

  // Reactive variables - Core theme state
  final RxBool _isDarkMode = false.obs;
  final RxBool _followSystemTheme = true.obs;
  final Rx<ThemeMode> _themeMode = ThemeMode.system.obs;
  final Rx<AppThemeMode> _appThemeMode = AppThemeMode.system.obs;
  final Rx<TimeOfDay> _autoThemeStartTime =
      const TimeOfDay(hour: 18, minute: 0).obs;
  final Rx<TimeOfDay> _autoThemeEndTime =
      const TimeOfDay(hour: 6, minute: 0).obs;
  final RxBool _themeTransitionEnabled = true.obs;
  final RxBool _isSystemDarkMode = false.obs;

  // Enhanced accessibility and customization options
  final RxBool _highContrastEnabled = false.obs;
  final RxDouble _textScaleFactor = 1.0.obs;
  final RxBool _reducedMotionEnabled = false.obs;
  final RxBool _dynamicColorEnabled = false.obs;
  final Rx<Color> _customSeedColor = const Color(0xFF2196F3).obs;

  // Performance and state tracking
  final RxBool _isInitialized = false.obs;
  final RxString _themeChangeReason = 'initial'.obs;
  final RxInt _themeChangeCount = 0.obs;

  // Getters - Core theme state
  bool get isDarkMode => _isDarkMode.value;
  bool get followSystemTheme => _followSystemTheme.value;
  ThemeMode get themeMode => _themeMode.value;
  AppThemeMode get appThemeMode => _appThemeMode.value;
  TimeOfDay get autoThemeStartTime => _autoThemeStartTime.value;
  TimeOfDay get autoThemeEndTime => _autoThemeEndTime.value;
  bool get themeTransitionEnabled => _themeTransitionEnabled.value;
  bool get isSystemDarkMode => _isSystemDarkMode.value;

  // Getters - Enhanced features
  bool get highContrastEnabled => _highContrastEnabled.value;
  double get textScaleFactor => _textScaleFactor.value;
  bool get reducedMotionEnabled => _reducedMotionEnabled.value;
  bool get dynamicColorEnabled => _dynamicColorEnabled.value;
  Color get customSeedColor => _customSeedColor.value;
  bool get isInitialized => _isInitialized.value;
  String get themeChangeReason => _themeChangeReason.value;
  int get themeChangeCount => _themeChangeCount.value;

  // Current theme colors for easy access
  ColorScheme get colorScheme => Get.theme.colorScheme;
  TextTheme get textTheme => Get.theme.textTheme;

  // Quick access to theme data with dynamic color support
  ThemeData get lightTheme {
    if (_dynamicColorEnabled.value &&
        _customSeedColor.value != const Color(0xFF2196F3)) {
      final dynamicColorScheme = AppTheme.createDynamicColorScheme(
        seedColor: _customSeedColor.value,
        brightness: Brightness.light,
      );
      return AppTheme.lightTheme.copyWith(colorScheme: dynamicColorScheme);
    }
    return AppTheme.lightTheme;
  }

  ThemeData get darkTheme {
    if (_dynamicColorEnabled.value &&
        _customSeedColor.value != const Color(0xFF2196F3)) {
      final dynamicColorScheme = AppTheme.createDynamicColorScheme(
        seedColor: _customSeedColor.value,
        brightness: Brightness.dark,
      );
      return AppTheme.darkTheme.copyWith(colorScheme: dynamicColorScheme);
    }
    return AppTheme.darkTheme;
  }

  // Theme mode descriptions for UI
  String get currentThemeDescription {
    switch (_appThemeMode.value) {
      case AppThemeMode.light:
        return 'Light theme';
      case AppThemeMode.dark:
        return 'Dark theme';
      case AppThemeMode.system:
        return 'Follow system settings';
      case AppThemeMode.auto:
        return 'Automatic (${_formatTime(_autoThemeStartTime.value)} - ${_formatTime(_autoThemeEndTime.value)})';
    }
  }

  String get detailedThemeInfo {
    final buffer = StringBuffer();
    buffer.writeln('Current Mode: ${isDarkMode ? 'Dark' : 'Light'}');
    buffer.writeln('Theme Mode: ${appThemeMode.name.toUpperCase()}');
    buffer.writeln('System Dark: ${isSystemDarkMode ? 'Yes' : 'No'}');
    buffer.writeln('High Contrast: ${highContrastEnabled ? 'Yes' : 'No'}');
    buffer.writeln('Text Scale: ${textScaleFactor.toStringAsFixed(1)}x');
    buffer.writeln('Reduced Motion: ${reducedMotionEnabled ? 'Yes' : 'No'}');
    buffer.writeln('Dynamic Colors: ${dynamicColorEnabled ? 'Yes' : 'No'}');
    buffer.writeln('Transitions: ${themeTransitionEnabled ? 'Yes' : 'No'}');
    return buffer.toString();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize asynchronously to avoid blocking the main thread
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeStorage();
    });
  }

  Future<void> _initializeStorage() async {
    try {
      _storage = GetStorage();
      await _loadThemePreferences();

      // Listen to system theme changes with debouncing to prevent rapid updates
      ever(
          _followSystemTheme, (_) => _debounceUpdate(() => _updateThemeMode()));
      ever(_isDarkMode, (_) => _debounceUpdate(() => _updateThemeMode()));
      ever(_appThemeMode,
          (_) => _debounceUpdate(() => _handleAppThemeModeChange()));
      ever(_dynamicColorEnabled,
          (_) => _debounceUpdate(() => _updateThemeMode()));
      ever(_customSeedColor, (_) => _debounceUpdate(() => _updateThemeMode()));

      // Listen to system brightness changes
      WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
          () {
        _updateSystemDarkMode();
        if (_appThemeMode.value == AppThemeMode.system) {
          _updateThemeMode(reason: 'system_change');
        }
      };

      // Set up auto theme timer if needed
      if (_appThemeMode.value == AppThemeMode.auto) {
        _setupAutoThemeTimer();
      }

      _isInitialized.value = true;
    } catch (e) {
      debugPrint('Error initializing theme storage: $e');
      _setDefaultTheme();
      _isInitialized.value = true;
    }
  }

  Future<void> _loadThemePreferences() async {
    try {
      // Load core theme preferences
      _followSystemTheme.value = _storage.read(_systemThemeKey) ?? true;
      _themeTransitionEnabled.value =
          _storage.read(_themeTransitionEnabledKey) ?? true;

      // Load app theme mode
      final savedAppThemeMode = _storage.read(_appThemeModeKey);
      if (savedAppThemeMode != null) {
        _appThemeMode.value = AppThemeMode.values[savedAppThemeMode];
      }

      // Load auto theme times
      final startTimeData = _storage.read(_autoThemeStartTimeKey);
      if (startTimeData != null) {
        _autoThemeStartTime.value = TimeOfDay(
          hour: startTimeData['hour'] ?? 18,
          minute: startTimeData['minute'] ?? 0,
        );
      }

      final endTimeData = _storage.read(_autoThemeEndTimeKey);
      if (endTimeData != null) {
        _autoThemeEndTime.value = TimeOfDay(
          hour: endTimeData['hour'] ?? 6,
          minute: endTimeData['minute'] ?? 0,
        );
      }

      // Load accessibility and customization preferences
      _highContrastEnabled.value = _storage.read(_highContrastKey) ?? false;
      _textScaleFactor.value = _storage.read(_textScaleFactorKey) ?? 1.0;
      _reducedMotionEnabled.value = _storage.read(_reducedMotionKey) ?? false;
      _dynamicColorEnabled.value = _storage.read(_dynamicColorKey) ?? false;

      final customColorValue = _storage.read(_customSeedColorKey);
      if (customColorValue != null) {
        try {
          // Ensure we're working with an integer value
          int colorInt;
          if (customColorValue is int) {
            colorInt = customColorValue;
          } else if (customColorValue is String) {
            colorInt = int.parse(customColorValue);
          } else {
            // Fallback to default color if invalid type
            colorInt = const Color(0xFF2196F3).value;
          }
          _customSeedColor.value = Color(colorInt);
        } catch (e) {
          debugPrint('Error parsing custom seed color: $e');
          _customSeedColor.value = const Color(0xFF2196F3);
        }
      }

      // Update system dark mode status
      _updateSystemDarkMode();

      // Set initial theme based on app theme mode
      await _applyThemeBasedOnMode();
    } catch (e) {
      debugPrint('Error loading theme preferences: $e');
      _setDefaultTheme();
    }
  }

  void _setDefaultTheme() {
    _followSystemTheme.value = true;
    _themeMode.value = ThemeMode.system;
    _updateDarkModeFromSystem();
  }

  void _updateDarkModeFromSystem() {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _isDarkMode.value = brightness == Brightness.dark;
  }

  void _updateThemeMode({String reason = 'user_action'}) {
    _themeChangeReason.value = reason;
    _themeChangeCount.value++;

    if (_followSystemTheme.value) {
      _themeMode.value = ThemeMode.system;
      _updateDarkModeFromSystem();
    } else {
      _themeMode.value = _isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
    }

    Get.changeThemeMode(_themeMode.value);
    Get.changeTheme(_isDarkMode.value ? darkTheme : lightTheme);
    update(); // Notify GetBuilder widgets
  }

  /// Toggle between light and dark theme
  Future<void> toggleTheme() async {
    try {
      if (_followSystemTheme.value) {
        // If following system, switch to manual mode with opposite of current
        _followSystemTheme.value = false;
        _isDarkMode.value = !_isDarkMode.value;
        _appThemeMode.value =
            _isDarkMode.value ? AppThemeMode.dark : AppThemeMode.light;
      } else {
        // Just toggle the current mode
        _isDarkMode.value = !_isDarkMode.value;
        _appThemeMode.value =
            _isDarkMode.value ? AppThemeMode.dark : AppThemeMode.light;
      }

      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error toggling theme: $e');
    }
  }

  /// Set specific theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      if (mode == ThemeMode.system) {
        _followSystemTheme.value = true;
        _themeMode.value = ThemeMode.system;
        _appThemeMode.value = AppThemeMode.system;
        _updateDarkModeFromSystem();
      } else {
        _followSystemTheme.value = false;
        _isDarkMode.value = mode == ThemeMode.dark;
        _themeMode.value = mode;
        _appThemeMode.value =
            mode == ThemeMode.dark ? AppThemeMode.dark : AppThemeMode.light;
      }

      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting theme mode: $e');
    }
  }

  /// Enable/disable following system theme
  Future<void> setFollowSystemTheme(bool follow) async {
    try {
      _followSystemTheme.value = follow;

      if (follow) {
        _themeMode.value = ThemeMode.system;
        _appThemeMode.value = AppThemeMode.system;
        _updateDarkModeFromSystem();
      }

      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting follow system theme: $e');
    }
  }

  /// Set app theme mode (enhanced version)
  Future<void> setAppThemeMode(AppThemeMode mode) async {
    try {
      _appThemeMode.value = mode;
      _handleAppThemeModeChange();
      _updateThemeMode(reason: 'user_selection');
      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting app theme mode: $e');
    }
  }

  /// Set auto theme times
  Future<void> setAutoThemeTimes({
    required TimeOfDay startTime,
    required TimeOfDay endTime,
  }) async {
    try {
      _autoThemeStartTime.value = startTime;
      _autoThemeEndTime.value = endTime;

      if (_appThemeMode.value == AppThemeMode.auto) {
        _updateAutoTheme();
      }

      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting auto theme times: $e');
    }
  }

  /// Enable/disable theme transitions
  Future<void> setThemeTransitionEnabled(bool enabled) async {
    try {
      _themeTransitionEnabled.value = enabled;
      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting theme transition: $e');
    }
  }

  /// Enable/disable high contrast mode
  Future<void> setHighContrastEnabled(bool enabled) async {
    try {
      _highContrastEnabled.value = enabled;
      await _saveThemePreferences();
      _updateThemeMode(reason: 'accessibility_change');
    } catch (e) {
      debugPrint('Error setting high contrast: $e');
    }
  }

  /// Set text scale factor for accessibility
  Future<void> setTextScaleFactor(double factor) async {
    try {
      _textScaleFactor.value = factor.clamp(0.8, 2.0);
      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting text scale factor: $e');
    }
  }

  /// Enable/disable reduced motion for accessibility
  Future<void> setReducedMotionEnabled(bool enabled) async {
    try {
      _reducedMotionEnabled.value = enabled;
      if (enabled) {
        _themeTransitionEnabled.value = false;
      }
      await _saveThemePreferences();
    } catch (e) {
      debugPrint('Error setting reduced motion: $e');
    }
  }

  /// Enable/disable dynamic colors
  Future<void> setDynamicColorEnabled(bool enabled) async {
    try {
      _dynamicColorEnabled.value = enabled;
      await _saveThemePreferences();
      _updateThemeMode(reason: 'dynamic_color_change');
    } catch (e) {
      debugPrint('Error setting dynamic color: $e');
    }
  }

  /// Set custom seed color for dynamic theming
  Future<void> setCustomSeedColor(Color color) async {
    try {
      _customSeedColor.value = color;
      if (_dynamicColorEnabled.value) {
        await _saveThemePreferences();
        _updateThemeMode(reason: 'seed_color_change');
      }
    } catch (e) {
      debugPrint('Error setting custom seed color: $e');
    }
  }

  /// Reset all theme settings to defaults
  Future<void> resetToDefaults() async {
    try {
      _followSystemTheme.value = true;
      _themeMode.value = ThemeMode.system;
      _appThemeMode.value = AppThemeMode.system;
      _autoThemeStartTime.value = const TimeOfDay(hour: 18, minute: 0);
      _autoThemeEndTime.value = const TimeOfDay(hour: 6, minute: 0);
      _themeTransitionEnabled.value = true;
      _highContrastEnabled.value = false;
      _textScaleFactor.value = 1.0;
      _reducedMotionEnabled.value = false;
      _dynamicColorEnabled.value = false;
      _customSeedColor.value = const Color(0xFF2196F3);

      await _saveThemePreferences();
      _updateThemeMode(reason: 'reset_to_defaults');
    } catch (e) {
      debugPrint('Error resetting theme settings: $e');
    }
  }

  /// Get theme mode options for UI
  List<Map<String, dynamic>> get themeOptions => [
        {
          'mode': AppThemeMode.light,
          'title': 'light'.tr,
          'subtitle': 'always_use_light_theme'.tr,
          'icon': Icons.light_mode,
          'isSelected': _appThemeMode.value == AppThemeMode.light,
        },
        {
          'mode': AppThemeMode.dark,
          'title': 'dark'.tr,
          'subtitle': 'always_use_dark_theme'.tr,
          'icon': Icons.dark_mode,
          'isSelected': _appThemeMode.value == AppThemeMode.dark,
        },
        {
          'mode': AppThemeMode.system,
          'title': 'system'.tr,
          'subtitle': 'follow_system_settings'.tr,
          'icon': Icons.brightness_auto,
          'isSelected': _appThemeMode.value == AppThemeMode.system,
        },
        {
          'mode': AppThemeMode.auto,
          'title': 'automatic'.tr,
          'subtitle': 'based_on_time_of_day'.tr,
          'icon': Icons.schedule,
          'isSelected': _appThemeMode.value == AppThemeMode.auto,
        },
      ];

  /// Get accessibility options for UI
  List<Map<String, dynamic>> get accessibilityOptions => [
        {
          'key': 'high_contrast',
          'title': 'High Contrast',
          'subtitle': 'Increase color contrast for better visibility',
          'icon': Icons.contrast,
          'value': _highContrastEnabled.value,
          'type': 'switch',
        },
        {
          'key': 'text_scale',
          'title': 'Text Size',
          'subtitle': 'Adjust text size for readability',
          'icon': Icons.format_size,
          'value': _textScaleFactor.value,
          'type': 'slider',
          'min': 0.8,
          'max': 2.0,
        },
        {
          'key': 'reduced_motion',
          'title': 'Reduce Motion',
          'subtitle': 'Minimize animations and transitions',
          'icon': Icons.accessibility,
          'value': _reducedMotionEnabled.value,
          'type': 'switch',
        },
      ];

  Future<void> _saveThemePreferences() async {
    try {
      // Save core theme preferences
      await _storage.write(_systemThemeKey, _followSystemTheme.value);
      await _storage.write(_themeKey, _themeMode.value.index);
      await _storage.write(_appThemeModeKey, _appThemeMode.value.index);
      await _storage.write(
          _themeTransitionEnabledKey, _themeTransitionEnabled.value);

      // Save auto theme times
      await _storage.write(_autoThemeStartTimeKey, {
        'hour': _autoThemeStartTime.value.hour,
        'minute': _autoThemeStartTime.value.minute,
      });
      await _storage.write(_autoThemeEndTimeKey, {
        'hour': _autoThemeEndTime.value.hour,
        'minute': _autoThemeEndTime.value.minute,
      });

      // Save accessibility and customization preferences
      await _storage.write(_highContrastKey, _highContrastEnabled.value);
      await _storage.write(_textScaleFactorKey, _textScaleFactor.value);
      await _storage.write(_reducedMotionKey, _reducedMotionEnabled.value);
      await _storage.write(_dynamicColorKey, _dynamicColorEnabled.value);
      await _storage.write(_customSeedColorKey, _customSeedColor.value.value);
    } catch (e) {
      debugPrint('Error saving theme preferences: $e');
    }
  }

  void _updateSystemDarkMode() {
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _isSystemDarkMode.value = brightness == Brightness.dark;
  }

  void _handleAppThemeModeChange() {
    switch (_appThemeMode.value) {
      case AppThemeMode.light:
        _isDarkMode.value = false;
        _followSystemTheme.value = false;
        break;
      case AppThemeMode.dark:
        _isDarkMode.value = true;
        _followSystemTheme.value = false;
        break;
      case AppThemeMode.system:
        _followSystemTheme.value = true;
        _isDarkMode.value = _isSystemDarkMode.value;
        break;
      case AppThemeMode.auto:
        _followSystemTheme.value = false;
        _setupAutoThemeTimer();
        _updateAutoTheme();
        break;
    }
  }

  Future<void> _applyThemeBasedOnMode() async {
    _handleAppThemeModeChange();
    _updateThemeMode(reason: 'initial_load');
  }

  void _setupAutoThemeTimer() {
    // Cancel existing timer if any
    _autoThemeTimer?.cancel();

    // Calculate if it should be dark based on current time
    _updateAutoTheme();

    // Set up periodic timer to check for time changes every minute
    _autoThemeTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_appThemeMode.value == AppThemeMode.auto) {
        _updateAutoTheme();
      } else {
        // Cancel timer if no longer in auto mode
        timer.cancel();
        _autoThemeTimer = null;
      }
    });
  }

  void _updateAutoTheme() {
    if (_appThemeMode.value != AppThemeMode.auto) return;

    final now = TimeOfDay.now();
    final shouldBeDark = _isTimeInDarkPeriod(now);

    if (_isDarkMode.value != shouldBeDark) {
      _isDarkMode.value = shouldBeDark;
      _updateThemeMode(reason: 'auto_schedule');
    }
  }

  bool _isTimeInDarkPeriod(TimeOfDay currentTime) {
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    final startMinutes =
        _autoThemeStartTime.value.hour * 60 + _autoThemeStartTime.value.minute;
    final endMinutes =
        _autoThemeEndTime.value.hour * 60 + _autoThemeEndTime.value.minute;

    if (startMinutes > endMinutes) {
      // Dark period spans midnight (e.g., 18:00 to 06:00)
      return currentMinutes >= startMinutes || currentMinutes < endMinutes;
    } else {
      // Dark period within same day (e.g., 06:00 to 18:00) - this would be unusual for dark theme
      return currentMinutes >= startMinutes && currentMinutes < endMinutes;
    }
  }

  /// Get color based on current theme
  Color getThemedColor({
    required Color lightColor,
    required Color darkColor,
  }) {
    return _isDarkMode.value ? darkColor : lightColor;
  }

  /// Get icon based on current theme
  IconData getThemedIcon({
    required IconData lightIcon,
    required IconData darkIcon,
  }) {
    return _isDarkMode.value ? darkIcon : lightIcon;
  }

  /// Get text style with theme-appropriate color
  TextStyle getThemedTextStyle(TextStyle baseStyle) {
    return baseStyle.copyWith(
      color: colorScheme.onSurface,
    );
  }

  /// Get elevation-aware surface color
  Color getSurfaceColor({double elevation = 0}) {
    return AppTheme.getSurfaceColor(
      colorScheme: colorScheme,
      elevation: elevation,
    );
  }

  /// Quick access to common theme colors
  Color get primaryColor => colorScheme.primary;
  Color get backgroundColor => colorScheme.background;
  Color get surfaceColor => colorScheme.surface;
  Color get onPrimaryColor => colorScheme.onPrimary;
  Color get onBackgroundColor => colorScheme.onBackground;
  Color get onSurfaceColor => colorScheme.onSurface;
  Color get errorColor => colorScheme.error;
  Color get onErrorColor => colorScheme.onError;
  Color get successColor => AppColors.success;
  Color get warningColor => AppColors.warning;
  Color get infoColor => AppColors.info;

  /// Helper method to get theme-appropriate AppBar style
  SystemUiOverlayStyle get systemOverlayStyle {
    return _isDarkMode.value
        ? const SystemUiOverlayStyle(
            statusBarBrightness: Brightness.dark,
            statusBarIconBrightness: Brightness.light,
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.darkSurface,
            systemNavigationBarIconBrightness: Brightness.light,
          )
        : const SystemUiOverlayStyle(
            statusBarBrightness: Brightness.light,
            statusBarIconBrightness: Brightness.dark,
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.white,
            systemNavigationBarIconBrightness: Brightness.dark,
          );
  }

  /// Export theme settings for backup/sync
  Map<String, dynamic> exportThemeSettings() {
    return {
      'app_theme_mode': _appThemeMode.value.index,
      'follow_system_theme': _followSystemTheme.value,
      'auto_start_time': {
        'hour': _autoThemeStartTime.value.hour,
        'minute': _autoThemeStartTime.value.minute,
      },
      'auto_end_time': {
        'hour': _autoThemeEndTime.value.hour,
        'minute': _autoThemeEndTime.value.minute,
      },
      'theme_transition_enabled': _themeTransitionEnabled.value,
      'high_contrast_enabled': _highContrastEnabled.value,
      'text_scale_factor': _textScaleFactor.value,
      'reduced_motion_enabled': _reducedMotionEnabled.value,
      'dynamic_color_enabled': _dynamicColorEnabled.value,
      'custom_seed_color': _customSeedColor.value.value,
      'export_timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Import theme settings from backup/sync
  Future<bool> importThemeSettings(Map<String, dynamic> settings) async {
    try {
      if (settings.containsKey('app_theme_mode')) {
        _appThemeMode.value = AppThemeMode.values[settings['app_theme_mode']];
      }
      if (settings.containsKey('follow_system_theme')) {
        _followSystemTheme.value = settings['follow_system_theme'];
      }
      if (settings.containsKey('auto_start_time')) {
        final startTime = settings['auto_start_time'];
        _autoThemeStartTime.value = TimeOfDay(
          hour: startTime['hour'],
          minute: startTime['minute'],
        );
      }
      if (settings.containsKey('auto_end_time')) {
        final endTime = settings['auto_end_time'];
        _autoThemeEndTime.value = TimeOfDay(
          hour: endTime['hour'],
          minute: endTime['minute'],
        );
      }
      if (settings.containsKey('theme_transition_enabled')) {
        _themeTransitionEnabled.value = settings['theme_transition_enabled'];
      }
      if (settings.containsKey('high_contrast_enabled')) {
        _highContrastEnabled.value = settings['high_contrast_enabled'];
      }
      if (settings.containsKey('text_scale_factor')) {
        _textScaleFactor.value = settings['text_scale_factor'];
      }
      if (settings.containsKey('reduced_motion_enabled')) {
        _reducedMotionEnabled.value = settings['reduced_motion_enabled'];
      }
      if (settings.containsKey('dynamic_color_enabled')) {
        _dynamicColorEnabled.value = settings['dynamic_color_enabled'];
      }
      if (settings.containsKey('custom_seed_color')) {
        _customSeedColor.value = Color(settings['custom_seed_color']);
      }

      await _saveThemePreferences();
      _updateThemeMode(reason: 'settings_import');
      return true;
    } catch (e) {
      debugPrint('Error importing theme settings: $e');
      return false;
    }
  }

  /// Debounce rapid updates to prevent performance issues
  void _debounceUpdate(VoidCallback callback) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 50), callback);
  }

  @override
  void onClose() {
    // Clean up timers
    _autoThemeTimer?.cancel();
    _autoThemeTimer = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    super.onClose();
  }
}
