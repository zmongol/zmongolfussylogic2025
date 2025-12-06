/// Consonant skeleton utility for vowel-skipping matching.
///
/// In Mongolian typing, users often skip vowels (a, e, o, u) and sometimes 'n'
/// for high-speed writing. This utility helps match such abbreviated inputs
/// to full words.
///
/// Examples:
/// - "mgl" → matches "monggol" (skipped o, o)
/// - "tl" → matches "tala" (skipped a, a)
/// - "hmn" → matches "humun" (skipped u, u)
class ConsonantSkeleton {
  /// High-frequency letters that are commonly skipped in Mongolian typing
  static const Set<String> _skippableVowels = {'a', 'e', 'o', 'u'};

  /// Sometimes 'n' is also skipped, but less frequently
  static const Set<String> _optionalSkippable = {'n'};

  /// Extract consonant skeleton from a Latin string (removing vowels)
  ///
  /// Examples:
  /// - "monggol" → "mggl"
  /// - "tala" → "tl"
  /// - "humun" → "hmn"
  static String extractSkeleton(String input, {bool includeN = true}) {
    if (input.isEmpty) return '';

    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final char = input[i].toLowerCase();

      // Skip vowels
      if (_skippableVowels.contains(char)) {
        continue;
      }

      // Optionally skip 'n'
      if (!includeN && _optionalSkippable.contains(char)) {
        continue;
      }

      buffer.write(char);
    }

    return buffer.toString();
  }

  /// Check if an input skeleton matches a word skeleton
  ///
  /// This uses fuzzy matching to allow some differences:
  /// - "mgl" matches "mggl" (one extra consonant in word)
  /// - "tl" matches "tl" (exact match)
  static bool skeletonMatches(String inputSkeleton, String wordSkeleton) {
    if (inputSkeleton.isEmpty || wordSkeleton.isEmpty) {
      return false;
    }

    // Exact match
    if (inputSkeleton == wordSkeleton) {
      return true;
    }

    // Check if input skeleton is a subsequence of word skeleton
    // This handles cases where word has more consonants than input
    // e.g., "mgl" is subsequence of "mggl"
    return _isSubsequence(inputSkeleton, wordSkeleton);
  }

  /// Calculate skeleton similarity score (0.0 to 1.0)
  /// Higher score = better match
  static double skeletonSimilarity(String inputSkeleton, String wordSkeleton) {
    if (inputSkeleton.isEmpty || wordSkeleton.isEmpty) {
      return 0.0;
    }

    // Exact match
    if (inputSkeleton == wordSkeleton) {
      return 1.0;
    }

    // Check subsequence match
    if (_isSubsequence(inputSkeleton, wordSkeleton)) {
      // Score based on length ratio
      // Closer lengths = higher score
      final ratio = inputSkeleton.length / wordSkeleton.length;
      return 0.7 + (ratio * 0.3); // Range: 0.7 to 1.0
    }

    // Calculate edit distance similarity
    final distance = _levenshteinDistance(inputSkeleton, wordSkeleton);
    final maxLength = inputSkeleton.length > wordSkeleton.length
        ? inputSkeleton.length
        : wordSkeleton.length;

    final similarity = 1.0 - (distance / maxLength);
    return similarity > 0 ? similarity : 0.0;
  }

  /// Check if 'short' is a subsequence of 'long'
  /// Example: "mgl" is subsequence of "mggl"
  static bool _isSubsequence(String short, String long) {
    int shortIdx = 0;
    int longIdx = 0;

    while (shortIdx < short.length && longIdx < long.length) {
      if (short[shortIdx] == long[longIdx]) {
        shortIdx++;
      }
      longIdx++;
    }

    return shortIdx == short.length;
  }

  /// Calculate Levenshtein distance between two strings
  static int _levenshteinDistance(String s1, String s2) {
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    final len1 = s1.length;
    final len2 = s2.length;

    // Create distance matrix
    final matrix = List.generate(
      len1 + 1,
      (i) => List.filled(len2 + 1, 0),
    );

    // Initialize first row and column
    for (int i = 0; i <= len1; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= len2; j++) {
      matrix[0][j] = j;
    }

    // Calculate distances
    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = _min3(
          matrix[i - 1][j] + 1,      // deletion
          matrix[i][j - 1] + 1,      // insertion
          matrix[i - 1][j - 1] + cost // substitution
        );
      }
    }

    return matrix[len1][len2];
  }

  /// Helper to find minimum of 3 integers
  static int _min3(int a, int b, int c) {
    int min = a;
    if (b < min) min = b;
    if (c < min) min = c;
    return min;
  }

  /// Extract multiple skeleton variations for better matching
  /// Returns skeletons with different 'n' inclusion strategies
  static List<String> extractSkeletonVariations(String input) {
    final variations = <String>{};

    // Full consonant skeleton (keeping 'n')
    variations.add(extractSkeleton(input, includeN: true));

    // Skeleton without 'n'
    final withoutN = extractSkeleton(input, includeN: false);
    if (withoutN.isNotEmpty) {
      variations.add(withoutN);
    }

    return variations.toList();
  }
}
