import 'dart:io';

/// Translation Validation Script
///
/// This script validates that all languages have complete translations
/// and identifies any missing or untranslated keys.

void main() async {
  print('🌍 ABTA Translation Validation Tool');
  print('====================================');

  // Languages that should be supported
  final supportedLanguages = [
    'en_US',
    'hi_IN',
    'bn_IN',
    'te_IN',
    'mr_IN',
    'ta_IN',
    'gu_IN',
    'kn_IN',
    'ml_IN',
    'pa_IN',
  ];

  print(
      '📋 Checking translations for ${supportedLanguages.length} languages...\n');

  // Read the translations file
  final translationsFile = File('lib/config/translations.dart');
  if (!await translationsFile.exists()) {
    print(
        '❌ Error: Translation file not found at lib/config/translations.dart');
    exit(1);
  }

  final content = await translationsFile.readAsString();

  // Parse translation keys from English (reference language)
  final englishKeys = _extractTranslationKeys(content, 'en_US');
  if (englishKeys.isEmpty) {
    print('❌ Error: No English translation keys found');
    exit(1);
  }

  print('📊 Found ${englishKeys.length} translation keys in English');
  print('🔍 Validating other languages...\n');

  bool allLanguagesComplete = true;
  final summary = <String, Map<String, dynamic>>{};

  for (String languageCode in supportedLanguages) {
    if (languageCode == 'en_US') continue; // Skip reference language

    final languageKeys = _extractTranslationKeys(content, languageCode);
    final missingKeys =
        englishKeys.where((key) => !languageKeys.contains(key)).toList();
    final completeness =
        ((languageKeys.length / englishKeys.length) * 100).toStringAsFixed(1);

    summary[languageCode] = {
      'total_keys': languageKeys.length,
      'missing_keys': missingKeys.length,
      'completeness': completeness,
      'missing_list': missingKeys,
    };

    if (missingKeys.isNotEmpty) {
      allLanguagesComplete = false;
      print(
          '❌ $languageCode: $completeness% complete (${missingKeys.length} missing keys)');
      if (missingKeys.length <= 10) {
        for (String key in missingKeys) {
          print('   - $key');
        }
      } else {
        print(
            '   - ${missingKeys.take(10).join(', ')} ... and ${missingKeys.length - 10} more');
      }
      print('');
    } else {
      print('✅ $languageCode: 100% complete');
    }
  }

  print('\n📈 VALIDATION SUMMARY');
  print('====================');

  if (allLanguagesComplete) {
    print('🎉 All languages are 100% complete!');
    print('✅ Total translation keys: ${englishKeys.length}');
    print('✅ All ${supportedLanguages.length - 1} languages fully translated');
  } else {
    print('⚠️  Some languages need additional translations:');

    for (String languageCode in supportedLanguages) {
      if (languageCode == 'en_US') continue;
      final data = summary[languageCode]!;
      print(
          '   $languageCode: ${data['completeness']}% (${data['missing_keys']} missing)');
    }

    print('\n🔧 To fix missing translations:');
    print('1. Open lib/config/translations.dart');
    print('2. Add missing keys to each language section');
    print('3. Use professional translation services for accuracy');
    print('4. Run this script again to verify completeness');
  }

  print('\n✅ Translation validation complete!');
}

/// Extract translation keys from the translations file for a specific language
Set<String> _extractTranslationKeys(String content, String languageCode) {
  final keys = <String>{};

  // Find the language section
  final langPattern =
      RegExp(r"'" + languageCode + r"':\s*\{([^}]+(?:\{[^}]*\}[^}]*)*)\}");
  final match = langPattern.firstMatch(content);

  if (match != null) {
    final langContent = match.group(1)!;

    // Extract all keys
    final keyPattern = RegExp(r"'([^']+)':\s*'");
    final keyMatches = keyPattern.allMatches(langContent);

    for (final keyMatch in keyMatches) {
      keys.add(keyMatch.group(1)!);
    }
  }

  return keys;
}
