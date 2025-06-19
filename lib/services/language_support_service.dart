import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Language Support Service
///
/// Comprehensive service to detect, log, and manage untranslated strings
/// Ensures every UI element supports multiple languages
class LanguageSupportService extends GetxService {
  static const String _logTag = '🌐 LANGUAGE_SUPPORT';

  // Track untranslated strings
  final Set<String> _missingTranslations = <String>{};
  final RxBool _isLoggingEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    if (kDebugMode) {
      appPrint('$_logTag Language Support Service initialized');
    }
  }

  /// Safe translation with fallback and logging
  String tr(String key, {Map<String, String>? namedArgs}) {
    try {
      // Check if translation exists
      if (!Get.translations.containsKey(Get.locale?.toString() ?? 'en_US') ||
          !Get.translations[Get.locale?.toString() ?? 'en_US']!
              .containsKey(key)) {
        _logMissingTranslation(key);

        // Return the key itself as fallback
        return _formatKey(key);
      }

      // Get the translation
      String translation =
          Get.translations[Get.locale?.toString() ?? 'en_US']![key] ?? key;

      // Apply named parameters if provided
      if (namedArgs != null) {
        namedArgs.forEach((paramKey, value) {
          translation = translation.replaceAll('@$paramKey', value);
        });
      }

      return translation;
    } catch (e) {
      if (kDebugMode) {
        appPrint('$_logTag Error translating "$key": $e');
      }
      return _formatKey(key);
    }
  }

  /// Format key to be human-readable as fallback
  String _formatKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : word)
        .join(' ');
  }

  /// Log missing translation
  void _logMissingTranslation(String key) {
    if (_isLoggingEnabled.value && !_missingTranslations.contains(key)) {
      _missingTranslations.add(key);
      if (kDebugMode) {
        appPrint(
            '$_logTag Missing translation: "$key" for locale: ${Get.locale?.toString()}');
      }
    }
  }

  /// Get all missing translations
  Set<String> get missingTranslations => Set.from(_missingTranslations);

  /// Clear missing translations log
  void clearMissingTranslations() {
    _missingTranslations.clear();
    if (kDebugMode) {
      appPrint('$_logTag Missing translations log cleared');
    }
  }

  /// Enable/disable logging
  void setLoggingEnabled(bool enabled) {
    _isLoggingEnabled.value = enabled;
  }

  /// Check if all required translations exist for current locale
  bool areAllTranslationsAvailable(List<String> requiredKeys) {
    final currentLocale = Get.locale?.toString() ?? 'en_US';
    final translations = Get.translations[currentLocale] ?? {};

    for (String key in requiredKeys) {
      if (!translations.containsKey(key)) {
        return false;
      }
    }
    return true;
  }

  /// Get translation completeness percentage
  double getTranslationCompleteness(List<String> allKeys) {
    if (allKeys.isEmpty) return 100.0;

    final currentLocale = Get.locale?.toString() ?? 'en_US';
    final translations = Get.translations[currentLocale] ?? {};

    int translatedCount = 0;
    for (String key in allKeys) {
      if (translations.containsKey(key) && translations[key]!.isNotEmpty) {
        translatedCount++;
      }
    }

    return (translatedCount / allKeys.length) * 100;
  }

  /// Generate translation report
  Map<String, dynamic> generateTranslationReport() {
    final currentLocale = Get.locale?.toString() ?? 'en_US';
    final translations = Get.translations[currentLocale] ?? {};

    return {
      'current_locale': currentLocale,
      'total_translations': translations.length,
      'missing_translations': _missingTranslations.length,
      'missing_keys': _missingTranslations.toList(),
      'translation_completeness':
          getTranslationCompleteness(translations.keys.toList()),
    };
  }

  /// Validate all translations for a specific locale
  List<String> validateTranslationsForLocale(String localeCode) {
    final List<String> issues = [];
    final translations = Get.translations[localeCode];

    if (translations == null) {
      issues.add('No translations found for locale: $localeCode');
      return issues;
    }

    // Check for empty translations
    translations.forEach((key, value) {
      if (value.isEmpty) {
        issues.add('Empty translation for key: $key');
      }

      // Check for untranslated placeholders
      if (value.contains('@') && !value.contains(' ')) {
        issues.add(
            'Possible untranslated placeholder in key: $key, value: $value');
      }
    });

    return issues;
  }

  /// Print comprehensive language support status
  void printLanguageSupportStatus() {
    if (!kDebugMode) return;

    appPrint('$_logTag ========== LANGUAGE SUPPORT STATUS ==========');
    appPrint('$_logTag Current Locale: ${Get.locale?.toString()}');
    appPrint('$_logTag Supported Locales: ${Get.translations.keys.join(', ')}');

    final report = generateTranslationReport();
    appPrint('$_logTag Total Translations: ${report['total_translations']}');
    appPrint(
        '$_logTag Missing Translations: ${report['missing_translations']}');
    appPrint(
        '$_logTag Translation Completeness: ${report['translation_completeness'].toStringAsFixed(1)}%');

    if (_missingTranslations.isNotEmpty) {
      appPrint('$_logTag Missing Keys:');
      for (String key in _missingTranslations) {
        appPrint('$_logTag   - $key');
      }
    }

    appPrint('$_logTag ============================================');
  }
}

/// Helper function for easy access
void appPrint(String message) {
  if (kDebugMode) {
    debugPrint(message);
  }
}
