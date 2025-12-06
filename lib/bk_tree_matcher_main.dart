import 'package:ime_mongol_package/algorithm/burhard_keller_tree.dart';
import 'package:ime_mongol_package/algorithm/score_marker.dart';
import 'package:ime_mongol_package/algorithm/consonant_skeleton.dart';
import 'package:ime_mongol_package/model/string_distance_info.dart';
import 'package:ime_mongol_package/model/suggest_word.dart';
import 'package:ime_mongol_package/model/word_entity.dart';

Iterable<SuggestWord> matchInBkMaps(
  Map<int, BurkhardKellerTree> bkTree,
  String str,
) {
  int n = str.length;
  ScoreMarker scoreMarker = ScoreMarker(str);

  // Calculate fuzzy tolerance based on input length
  // Allows 2-3 errors for typical words (more fuzzy!)
  int fuzzyTolerance = (n / 2).ceil(); // 50% of input length
  if (fuzzyTolerance < 2) fuzzyTolerance = 2; // Minimum 2 errors allowed
  if (fuzzyTolerance > 4) fuzzyTolerance = 4; // Maximum 4 errors to avoid noise

  // Extract consonant skeleton for vowel-skipping matching
  // e.g., "mgl" → matches "monggol", "tl" → matches "tala"
  final inputSkeleton = ConsonantSkeleton.extractSkeleton(str);
  final useSkeletonMatching = inputSkeleton.isNotEmpty && inputSkeleton != str;

  // Track which words we've already added to avoid duplicates
  final addedWords = <String>{};

  // Pass 1: Normal fuzzy matching
  for (int keyLength in bkTree.keys) {
    // Check words of similar length (within tolerance range)
    if (keyLength >= n - fuzzyTolerance && keyLength <= n + fuzzyTolerance + 3) {
      // Use fuzzyTolerance instead of (keyLength - n)
      List<StringDistanceInfo> partMatched =
          bkTree[keyLength]!.matching(str, fuzzyTolerance);
      if (partMatched.isEmpty) {
        continue;
      }
      for (StringDistanceInfo info in partMatched) {
        WordEntity we = info.getMountObject() as WordEntity;
        scoreMarker.setMaxFrequency(we.frequency);
        SuggestWord sw =
            SuggestWord(we.str, we.length, we.frequency, info.getDistance());
        scoreMarker.add(sw);
        addedWords.add(we.str);
      }
    }
  }

  // Pass 2: Consonant skeleton matching (if vowels detected in input)
  // This helps match "mgl" → "monggol", "tl" → "tala", etc.
  if (useSkeletonMatching) {
    // Check a wider range of word lengths since vowels are skipped
    // Input "mgl" (3 chars) could match "monggol" (7 chars)
    final minLength = n; // At least as long as input
    final maxLength = n * 3; // Up to 3x longer (reasonable for vowel insertion)

    for (int keyLength in bkTree.keys) {
      if (keyLength >= minLength && keyLength <= maxLength) {
        // Get all words of this length
        final tree = bkTree[keyLength];
        if (tree == null) continue;

        // For skeleton matching, we use a more generous tolerance
        // since we're comparing skeletons, not full words
        final skeletonTolerance = (inputSkeleton.length / 2).ceil() + 1;
        List<StringDistanceInfo> partMatched =
            tree.matching(str, skeletonTolerance + 2);

        for (StringDistanceInfo info in partMatched) {
          WordEntity we = info.getMountObject() as WordEntity;

          // Skip if already added in Pass 1
          if (addedWords.contains(we.str)) {
            continue;
          }

          // Extract consonant skeleton of candidate word
          final wordSkeleton = ConsonantSkeleton.extractSkeleton(we.str);

          // Check if skeletons match
          if (ConsonantSkeleton.skeletonMatches(inputSkeleton, wordSkeleton)) {
            scoreMarker.setMaxFrequency(we.frequency);

            // Calculate skeleton similarity for better scoring
            final skeletonSimilarity =
                ConsonantSkeleton.skeletonSimilarity(inputSkeleton, wordSkeleton);

            // Use skeleton similarity as a distance metric
            // Higher similarity = lower distance = better match
            final skeletonDistance = ((1.0 - skeletonSimilarity) * 5).round();

            SuggestWord sw = SuggestWord(
              we.str,
              we.length,
              we.frequency,
              skeletonDistance,
            );
            // Mark as skeleton match for potential scoring boost
            sw.isSkeletonMatch = true;
            sw.skeletonSimilarity = skeletonSimilarity;

            scoreMarker.add(sw);
            addedWords.add(we.str);
          }
        }
      }
    }
  }

  return scoreMarker.markAndFilter();
}
