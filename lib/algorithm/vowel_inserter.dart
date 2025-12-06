/// Vowel insertion utility for handling consonant-only inputs.
///
/// Implements Mongolian vowel harmony rules:
/// - Masculine vowels (back): a, o
/// - Feminine vowels (front): e, u (u = ü)
/// - Neutral vowel: i (can appear with any group)
/// - **Key rule**: Masculine and feminine vowels NEVER mix in one word!
///
/// Examples:
/// - "tl" + masculine → ["tala", "talo", "tola", "tolo", "tila", "tilo"]
/// - "tl" + feminine → ["tele", "telu", "tule", "tuli", "tile"]
/// - "mgl" + masculine → ["magal", "mogol", "mongol", "mangal"]
/// - "uhr" + feminine → ["uher", "uhur", "uhir"] (NOT "uhar" - violates harmony!)
class VowelInserter {
  /// Masculine vowels (back vowels) - can only combine with each other or 'i'
  static const List<String> masculineVowels = ['a', 'o'];

  /// Feminine vowels (front vowels) - can only combine with each other or 'i'
  static const List<String> feminineVowels = ['e', 'u']; // 'u' represents ü (front u)

  /// Neutral vowel - can appear with either masculine or feminine vowels
  static const String neutralVowel = 'i';

  /// All Mongolian vowels
  static const List<String> allVowels = ['a', 'o', 'u', 'e', 'i'];

  /// Consonants that indicate Mongolian consonant clusters
  static const Set<String> mongolianConsonants = {
    'b', 'c', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'm',
    'n', 'p', 'q', 'r', 's', 't', 'w', 'x', 'y', 'z'
  };

  /// Check if input is consonant-only (no vowels)
  static bool isConsonantOnly(String input) {
    if (input.isEmpty) return false;

    final lower = input.toLowerCase();
    for (int i = 0; i < lower.length; i++) {
      final char = lower[i];
      if (allVowels.contains(char)) {
        return false; // Found a vowel
      }
    }
    return true; // No vowels found
  }

  /// Check if input has insufficient vowels (partial vowel-skipping)
  /// Example: "humn" has only 1 vowel but might need 2 → "humun"
  static bool needsMoreVowels(String input) {
    if (input.isEmpty || input.length < 3) return false;

    final lower = input.toLowerCase();
    int vowelCount = 0;
    int consonantCount = 0;

    for (int i = 0; i < lower.length; i++) {
      final char = lower[i];
      if (allVowels.contains(char)) {
        vowelCount++;
      } else if (isConsonant(char)) {
        consonantCount++;
      }
    }

    // If mostly consonants (more than 60% consonants), likely needs more vowels
    if (consonantCount > 0) {
      final consonantRatio = consonantCount / (consonantCount + vowelCount);
      return consonantRatio > 0.6; // 60% or more consonants
    }

    return false;
  }

  /// Check if a character is a consonant
  static bool isConsonant(String char) {
    return mongolianConsonants.contains(char.toLowerCase());
  }

  /// Generate vowel insertion variations for consonant-only input.
  ///
  /// Strategy:
  /// - Insert vowels between consonants
  /// - Insert vowels at the end
  /// - Prioritize common Mongolian vowel patterns
  ///
  /// For "tl" (2 consonants):
  /// - Insert 1 vowel between: "tal", "tol", "tul", "tel", "til"
  /// - Insert 1 vowel at end: "tla", "tlo", "tlu", "tle", "tli"
  /// - Insert 2 vowels: "tala", "tola", "tula", etc.
  static List<String> generateVowelVariations(String input, {int maxVariations = 50}) {
    if (input.isEmpty || !isConsonantOnly(input)) {
      return [input]; // Return original if not consonant-only
    }

    final variations = <String>{};
    final consonants = input.toLowerCase().split('');

    // Strategy 1: Insert one vowel between each pair of consonants
    // "tl" → "tal", "tol", "tul", "tel", "til"
    if (consonants.length == 2) {
      for (final vowel in allVowels) {
        variations.add('${consonants[0]}$vowel${consonants[1]}');
      }
    }

    // Strategy 2: Insert vowels between all consonant pairs
    // "mgl" → "magal", "mogol", "mugal", "mongol", "mangal", etc.
    if (consonants.length >= 2 && consonants.length <= 4) {
      _insertVowelsBetweenConsonants(consonants, 0, '', variations, maxVariations);
    }

    // Strategy 3: Add vowel at the end
    // "tl" → "tla", "tlo", "tlu", "tle", "tli"
    for (final vowel in allVowels) {
      variations.add('$input$vowel');
    }

    // Strategy 4: Add vowel at the beginning (less common but possible)
    // "tl" → "atl", "otl", "utl", "etl", "itl"
    for (final vowel in allVowels) {
      variations.add('$vowel$input');
    }

    // Limit variations to avoid explosion
    final result = variations.take(maxVariations).toList();

    // Always include the original input as well
    if (!result.contains(input)) {
      result.insert(0, input);
    }

    return result;
  }

  /// Recursively insert vowels between consonants
  static void _insertVowelsBetweenConsonants(
    List<String> consonants,
    int index,
    String current,
    Set<String> results,
    int maxResults,
  ) {
    if (results.length >= maxResults) return;

    if (index >= consonants.length) {
      if (current.isNotEmpty) {
        results.add(current);
      }
      return;
    }

    final consonant = consonants[index];

    if (index == 0) {
      // First consonant - no vowel before it
      _insertVowelsBetweenConsonants(
        consonants,
        index + 1,
        consonant,
        results,
        maxResults,
      );
    } else {
      // Insert each vowel before this consonant
      for (final vowel in allVowels) {
        _insertVowelsBetweenConsonants(
          consonants,
          index + 1,
          current + vowel + consonant,
          results,
          maxResults,
        );
      }
    }
  }

  /// Generate smart variations based on Mongolian vowel harmony
  ///
  /// Handles two cases:
  /// 1. Full consonant-only: "hmn" → generates all vowel patterns
  /// 2. Partial vowels: "humn" → adds more vowels respecting existing ones
  ///
  /// Key rule: NEVER mix masculine and feminine vowels in one word!
  static List<String> generateSmartVariations(String input, {int maxVariations = 30}) {
    if (input.isEmpty) return [input];

    final variations = <String>{};

    // Case 1: Full consonant-only (e.g., "hmn")
    if (isConsonantOnly(input)) {
      final consonants = input.toLowerCase().split('');

      // Generate masculine vowel variations
      final masculineVariations = _generateHarmonyVariations(
        consonants,
        masculineVowels,
        maxVariations ~/ 2,
      );
      variations.addAll(masculineVariations);

      // Generate feminine vowel variations
      final feminineVariations = _generateHarmonyVariations(
        consonants,
        feminineVowels,
        maxVariations ~/ 2,
      );
      variations.addAll(feminineVariations);
    }
    // Case 2: Partial vowels (e.g., "humn" → "humun")
    else if (needsMoreVowels(input)) {
      final partialVariations = _generatePartialVowelVariations(
        input.toLowerCase(),
        maxVariations,
      );
      variations.addAll(partialVariations);
    }
    else {
      // Input has enough vowels, return as-is
      return [input];
    }

    final result = variations.take(maxVariations).toList();

    // Always include original
    if (!result.contains(input)) {
      result.insert(0, input);
    }

    return result;
  }

  /// Generate variations by adding vowels to partial input
  /// Example: "humn" → ["humun", "humen", "humin"] (respects 'u' = feminine)
  /// Respects existing vowels and vowel harmony
  static List<String> _generatePartialVowelVariations(
    String input,
    int maxVariations,
  ) {
    final variations = <String>{};

    // Detect which vowel group to use based on existing vowels
    final existingVowels = <String>[];
    for (int i = 0; i < input.length; i++) {
      final char = input[i];
      if (allVowels.contains(char)) {
        existingVowels.add(char);
      }
    }

    // Determine vowel harmony group from existing vowels
    List<String> vowelGroup;
    if (existingVowels.any((v) => masculineVowels.contains(v))) {
      // Has masculine vowels (a, o), use masculine group
      vowelGroup = [...masculineVowels, neutralVowel];
    } else if (existingVowels.any((v) => feminineVowels.contains(v))) {
      // Has feminine vowels (e, u), use feminine group
      vowelGroup = [...feminineVowels, neutralVowel];
    } else {
      // Only has 'i' (neutral) - ambiguous, try both groups
      final masculineVars = _insertAdditionalVowels(
        input,
        [...masculineVowels, neutralVowel],
        maxVariations ~/ 2,
      );
      final feminineVars = _insertAdditionalVowels(
        input,
        [...feminineVowels, neutralVowel],
        maxVariations ~/ 2,
      );
      variations.addAll(masculineVars);
      variations.addAll(feminineVars);
      return variations.toList();
    }

    // Insert additional vowels respecting the determined harmony
    final result = _insertAdditionalVowels(input, vowelGroup, maxVariations);
    variations.addAll(result);

    return variations.toList();
  }

  /// Insert additional vowels into input at strategic positions
  /// Example: "humn" → "humun", "human", "yabh" → "yaboho"
  static List<String> _insertAdditionalVowels(
    String input,
    List<String> vowelGroup,
    int maxCount,
  ) {
    final variations = <String>{};

    // Find positions where we can insert vowels (between consonants)
    final insertPositions = <int>[]..add(0); // Start with original positions
    for (int i = 1; i < input.length; i++) {
      final prevChar = input[i - 1];
      final currChar = input[i];

      // If two consonants are adjacent, we can insert a vowel between them
      if (isConsonant(prevChar) && isConsonant(currChar)) {
        insertPositions.add(i);
      }
    }

    // Always consider adding vowel at the end
    // Mongolian words can have repeated vowels (e.g., "yabho" → "yaboho")
    insertPositions.add(input.length);

    // Strategy 1: Insert single vowels at each position
    for (final pos in insertPositions) {
      if (pos == 0) continue; // Skip the 0 marker
      for (final vowel in vowelGroup) {
        final newWord = input.substring(0, pos) + vowel + input.substring(pos);
        variations.add(newWord);
        if (variations.length >= maxCount) return variations.toList();
      }
    }

    // Strategy 2: Insert vowels at MULTIPLE positions (for cases like "yabh" → "yaboho")
    // Try inserting at all combinations of 2 positions
    if (insertPositions.length > 2) {
      for (int i = 1; i < insertPositions.length; i++) {
        for (int j = i + 1; j < insertPositions.length; j++) {
          final pos1 = insertPositions[i];
          final pos2 = insertPositions[j];

          for (final vowel1 in vowelGroup) {
            for (final vowel2 in vowelGroup) {
              // Insert at pos1 first, then adjust pos2 for the insertion
              String newWord = input.substring(0, pos1) + vowel1 + input.substring(pos1);
              final adjustedPos2 = pos2 + 1; // Shift by 1 due to first insertion
              newWord = newWord.substring(0, adjustedPos2) + vowel2 + newWord.substring(adjustedPos2);
              variations.add(newWord);
              if (variations.length >= maxCount) return variations.toList();
            }
          }
        }
      }
    }

    return variations.toList();
  }

  /// Generate variations using only one vowel harmony group
  /// vowelGroup can be masculine or feminine, plus neutral 'i' can be added
  static List<String> _generateHarmonyVariations(
    List<String> consonants,
    List<String> vowelGroup,
    int maxCount,
  ) {
    final variations = <String>{};

    // Add neutral vowel 'i' to the available vowels
    final availableVowels = [...vowelGroup, neutralVowel];

    if (consonants.length == 2) {
      final c1 = consonants[0];
      final c2 = consonants[1];

      // C-V-C-V patterns: "tl" → "tala", "tolo", "tili", etc.
      for (final v1 in availableVowels) {
        for (final v2 in availableVowels) {
          variations.add('$c1$v1$c2$v2');
          if (variations.length >= maxCount) return variations.toList();
        }
      }

      // C-V-C pattern: "tl" → "tal", "tol", "til"
      for (final v in availableVowels) {
        variations.add('$c1$v$c2');
      }
    } else if (consonants.length == 3) {
      final c1 = consonants[0];
      final c2 = consonants[1];
      final c3 = consonants[2];

      // C-V-C-V-C pattern: "mgl" → "magal", "mogol", "mongol"
      for (final v1 in availableVowels) {
        for (final v2 in availableVowels) {
          variations.add('$c1$v1$c2$v2$c3');
          if (variations.length >= maxCount) return variations.toList();
        }
      }

      // C-V-C-C-V pattern: "mgl" → "mogla", "mangla"
      for (final v1 in availableVowels) {
        for (final v2 in availableVowels) {
          variations.add('$c1$v1$c2$c3$v2');
          if (variations.length >= maxCount) return variations.toList();
        }
      }

      // C-V-C-C pattern: "mgl" → "magl", "mogl"
      for (final v in availableVowels) {
        variations.add('$c1$v$c2$c3');
      }
    } else if (consonants.length >= 4) {
      // For longer consonant sequences, use recursive insertion
      _insertVowelsWithHarmony(
        consonants,
        0,
        '',
        variations,
        availableVowels,
        maxCount,
      );
    }

    return variations.toList();
  }

  /// Recursively insert vowels between consonants (respecting harmony)
  static void _insertVowelsWithHarmony(
    List<String> consonants,
    int index,
    String current,
    Set<String> results,
    List<String> vowelGroup,
    int maxResults,
  ) {
    if (results.length >= maxResults) return;

    if (index >= consonants.length) {
      if (current.isNotEmpty) {
        results.add(current);
      }
      return;
    }

    final consonant = consonants[index];

    if (index == 0) {
      // First consonant - no vowel before it
      _insertVowelsWithHarmony(
        consonants,
        index + 1,
        consonant,
        results,
        vowelGroup,
        maxResults,
      );
    } else {
      // Insert each vowel from the harmony group before this consonant
      for (final vowel in vowelGroup) {
        _insertVowelsWithHarmony(
          consonants,
          index + 1,
          current + vowel + consonant,
          results,
          vowelGroup,
          maxResults,
        );
      }
    }
  }

  /// Detect if input looks like vowels were skipped
  ///
  /// Returns confidence score 0.0-1.0 that vowels were intentionally skipped
  static double detectVowelSkipping(String input) {
    if (input.isEmpty) return 0.0;

    final lower = input.toLowerCase();
    int consonantCount = 0;
    int vowelCount = 0;

    for (int i = 0; i < lower.length; i++) {
      final char = lower[i];
      if (allVowels.contains(char)) {
        vowelCount++;
      } else if (isConsonant(char)) {
        consonantCount++;
      }
    }

    if (consonantCount == 0) return 0.0;

    // All consonants = very likely vowel-skipping
    if (vowelCount == 0 && consonantCount >= 2) {
      return 1.0;
    }

    // Mostly consonants = possibly vowel-skipping
    final consonantRatio = consonantCount / (consonantCount + vowelCount);
    if (consonantRatio > 0.7) {
      return consonantRatio;
    }

    return 0.0; // Probably normal input
  }
}
