import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class ProfanityFilterService extends GetxService {
  static ProfanityFilterService get to => Get.find();

  // Comprehensive list of inappropriate words in multiple languages
  static const List<String> _profanityWords = [
    // English profanity
    'fuck', 'shit', 'damn', 'bitch', 'asshole', 'bastard', 'crap', 'piss',
    'slut', 'whore', 'idiot', 'moron', 'stupid', 'dumb', 'retard', 'gay',
    'lesbian', 'fag', 'nigger', 'negro', 'chink', 'spic', 'wetback', 'kike',
    'gook', 'towelhead', 'raghead', 'terrorist', 'jihad', 'bomb', 'kill',
    'murder', 'rape', 'molest', 'abuse', 'violence', 'threat', 'hate',

    // Hindi/Urdu profanity (transliterated)
    'chutiya', 'bhosad', 'bhenchod', 'madarchod', 'randi', 'saala', 'kutta',
    'kutti', 'harami', 'kamina', 'gandu', 'lodu', 'chodu', 'bhen', 'maa',
    'bhosdike', 'gaandu', 'chutiye', 'behn', 'baap', 'teri', 'tere',

    // Common variations and masked versions
    'f*ck', 'sh*t', 'b*tch', 'a**hole', 'f@ck', 'sh!t', 'b!tch',
    'fuk', 'shyt', 'btch', 'azz', 'fack', 'phuck', 'shiit',

    // Threats and harmful content
    'scam', 'fraud', 'cheat', 'steal', 'rob', 'con', 'fake', 'lies',
    'liar', 'corrupt', 'bribe', 'money laundering', 'black money',
    'illegal', 'criminal', 'thief', 'robber', 'cheater', 'scammer',

    // Discriminatory terms
    'racist', 'sexist', 'bigot', 'discrimination', 'prejudice',
    'stereotype', 'bias', 'intolerance', 'hatred', 'supremacy',

    // Sexual content
    'sex', 'sexual', 'porn', 'nude', 'naked', 'breast', 'penis',
    'vagina', 'orgasm', 'masturbate', 'horny', 'sexy', 'erotic',

    // Drug-related
    'drugs', 'cocaine', 'heroin', 'marijuana', 'weed', 'meth',
    'addiction', 'dealer', 'smuggle', 'trafficking',

    // Spam indicators
    'click here', 'free money', 'earn fast', 'get rich quick',
    'limited time', 'act now', 'guaranteed', 'no risk', 'instant',
    'miracle', 'amazing offer', 'exclusive deal', 'winner',
  ];

  // Severity levels for different types of content
  static const Map<String, ProfanitySeverity> _severityMap = {
    // High severity - block immediately
    'fuck': ProfanitySeverity.high,
    'shit': ProfanitySeverity.high,
    'bitch': ProfanitySeverity.high,
    'asshole': ProfanitySeverity.high,
    'bastard': ProfanitySeverity.high,
    'chutiya': ProfanitySeverity.high,
    'bhenchod': ProfanitySeverity.high,
    'madarchod': ProfanitySeverity.high,
    'randi': ProfanitySeverity.high,
    'rape': ProfanitySeverity.high,
    'murder': ProfanitySeverity.high,
    'kill': ProfanitySeverity.high,
    'bomb': ProfanitySeverity.high,
    'terrorist': ProfanitySeverity.high,

    // Medium severity - warn user
    'damn': ProfanitySeverity.medium,
    'crap': ProfanitySeverity.medium,
    'stupid': ProfanitySeverity.medium,
    'idiot': ProfanitySeverity.medium,
    'moron': ProfanitySeverity.medium,
    'scam': ProfanitySeverity.medium,
    'fraud': ProfanitySeverity.medium,
    'cheat': ProfanitySeverity.medium,
    'fake': ProfanitySeverity.medium,
    'liar': ProfanitySeverity.medium,

    // Low severity - allow but flag for review
    'sex': ProfanitySeverity.low,
    'drugs': ProfanitySeverity.low,
    'click here': ProfanitySeverity.low,
    'free money': ProfanitySeverity.low,
  };

  // Pattern-based detection for more sophisticated filtering
  static final List<RegExp> _suspiciousPatterns = [
    // Repeated characters (possible spam)
    RegExp(r'(.)\1{4,}'),
    // Excessive capitalization
    RegExp(r'[A-Z]{10,}'),
    // Phone numbers in inappropriate context
    RegExp(r'\b\d{10,}\b.*(?:call|contact|whatsapp)'),
    // URLs and links
    RegExp(r'https?://[^\s]+'),
    // Email addresses
    RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b'),
    // Money amounts with suspicious context
    RegExp(
        r'\₹?\d+(?:,\d{3})*(?:\.\d{2})?\s*(?:lakh|crore|thousand|k|lac)?\s*(?:only|guaranteed|earn|profit|income)',
        caseSensitive: false),
  ];

  /// Check if text contains profanity
  ProfanityResult checkProfanity(String text) {
    if (text.trim().isEmpty) {
      return ProfanityResult(
        isClean: true,
        severity: ProfanitySeverity.none,
        detectedWords: [],
        suggestions: [],
        flaggedPatterns: [],
      );
    }

    final normalizedText = _normalizeText(text);
    final words = normalizedText.split(RegExp(r'\s+'));

    final List<String> detectedWords = [];
    final List<String> flaggedPatterns = [];
    ProfanitySeverity maxSeverity = ProfanitySeverity.none;

    // Check for explicit profanity words
    for (String word in words) {
      final cleanWord = _cleanWord(word);
      if (_profanityWords.contains(cleanWord.toLowerCase())) {
        detectedWords.add(word);
        final severity =
            _severityMap[cleanWord.toLowerCase()] ?? ProfanitySeverity.low;
        if (severity.index > maxSeverity.index) {
          maxSeverity = severity;
        }
      }
    }

    // Check for suspicious patterns
    for (RegExp pattern in _suspiciousPatterns) {
      if (pattern.hasMatch(normalizedText)) {
        flaggedPatterns.add(pattern.pattern);
        if (maxSeverity == ProfanitySeverity.none) {
          maxSeverity = ProfanitySeverity.low;
        }
      }
    }

    // Generate suggestions for improvement
    final suggestions = _generateSuggestions(detectedWords, flaggedPatterns);

    return ProfanityResult(
      isClean: detectedWords.isEmpty && flaggedPatterns.isEmpty,
      severity: maxSeverity,
      detectedWords: detectedWords,
      suggestions: suggestions,
      flaggedPatterns: flaggedPatterns,
    );
  }

  /// Clean text by replacing profanity with asterisks
  String cleanText(String text) {
    final result = checkProfanity(text);
    if (result.isClean) return text;

    String cleanedText = text;
    for (String word in result.detectedWords) {
      final replacement = _createReplacement(word);
      cleanedText = cleanedText.replaceAll(
          RegExp(word, caseSensitive: false), replacement);
    }

    return cleanedText;
  }

  /// Normalize text for consistent checking
  String _normalizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '') // Remove punctuation
        .replaceAll(RegExp(r'\s+'), ' ') // Normalize whitespace
        .trim();
  }

  /// Clean individual word for matching
  String _cleanWord(String word) {
    return word
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '') // Remove non-alphanumeric
        .replaceAll(RegExp(r'(.)\1+'), r'\1'); // Reduce repeated characters
  }

  /// Create asterisk replacement for profane words
  String _createReplacement(String word) {
    if (word.length <= 2) return '**';
    return word[0] + '*' * (word.length - 2) + word[word.length - 1];
  }

  /// Generate helpful suggestions for users
  List<String> _generateSuggestions(
      List<String> detectedWords, List<String> flaggedPatterns) {
    final List<String> suggestions = [];

    if (detectedWords.isNotEmpty) {
      suggestions.add('Please use respectful language in your review.');
      suggestions.add('Consider rephrasing without inappropriate words.');
      if (detectedWords.any((word) =>
          _severityMap[word.toLowerCase()] == ProfanitySeverity.high)) {
        suggestions.add(
            'Offensive language is not allowed and may result in account restrictions.');
      }
    }

    if (flaggedPatterns.isNotEmpty) {
      suggestions.add('Avoid sharing personal contact information in reviews.');
      suggestions.add('Keep reviews focused on professional experiences.');
      suggestions.add('Spam-like content will be automatically flagged.');
    }

    if (suggestions.isEmpty) {
      suggestions.add(
          'Your review looks great! Thank you for keeping it professional.');
    }

    return suggestions;
  }

  /// Check if user should be warned before submitting
  bool shouldWarnUser(ProfanityResult result) {
    return result.severity == ProfanitySeverity.medium ||
        result.severity == ProfanitySeverity.high;
  }

  /// Check if content should be blocked completely
  bool shouldBlockContent(ProfanityResult result) {
    return result.severity == ProfanitySeverity.high;
  }

  /// Get user-friendly message based on severity
  String getUserMessage(ProfanityResult result) {
    switch (result.severity) {
      case ProfanitySeverity.high:
        return 'Your review contains inappropriate content that cannot be posted. Please revise your message.';
      case ProfanitySeverity.medium:
        return 'Your review may contain inappropriate content. Please review before posting.';
      case ProfanitySeverity.low:
        return 'Please keep your review professional and focused on work experiences.';
      case ProfanitySeverity.none:
        return 'Your review looks good!';
    }
  }

  /// Log profanity detection for monitoring (without storing actual content)
  void _logProfanityDetection(ProfanityResult result, String userId) {
    if (!result.isClean) {
      debugPrint(
          'Profanity detected - Severity: ${result.severity}, User: $userId, Words: ${result.detectedWords.length}');
      // In production, this could be sent to analytics or monitoring service
    }
  }
}

/// Profanity detection result
class ProfanityResult {
  final bool isClean;
  final ProfanitySeverity severity;
  final List<String> detectedWords;
  final List<String> suggestions;
  final List<String> flaggedPatterns;

  ProfanityResult({
    required this.isClean,
    required this.severity,
    required this.detectedWords,
    required this.suggestions,
    required this.flaggedPatterns,
  });

  @override
  String toString() {
    return 'ProfanityResult(isClean: $isClean, severity: $severity, detectedWords: ${detectedWords.length}, suggestions: ${suggestions.length})';
  }
}

/// Severity levels for profanity
enum ProfanitySeverity {
  none, // Clean content
  low, // Mild issues, allow but flag
  medium, // Questionable content, warn user
  high, // Offensive content, block submission
}
