import 'dart:collection';
import 'dart:isolate';
import 'package:flutter/foundation.dart';

import 'package:ime_mongol_package/algorithm/burhard_keller_tree.dart';
import 'package:ime_mongol_package/algorithm/vowel_inserter.dart';
import 'package:ime_mongol_package/bk_tree_matcher_main.dart';
import 'package:ime_mongol_package/data/db_provider.dart';
import 'package:ime_mongol_package/data/mongol_words_repository.dart';
import 'package:ime_mongol_package/filter/key_filter.dart';
import 'package:ime_mongol_package/filter/key_filter_factory.dart';
import 'package:ime_mongol_package/letter/letter_shape_sequence.dart';
import 'package:ime_mongol_package/model/suggest_word.dart';
import 'package:ime_mongol_package/model/word_entity.dart';
import 'package:logger/logger.dart';

import 'keyboard/decomposer.dart';
import 'letter/splice/letter_splicer.dart';

/// LRU Cache for storing recent search results
class _LRUCache<K, V> {
  final int maxSize;
  final _cache = LinkedHashMap<K, V>();

  _LRUCache(this.maxSize);

  V? get(K key) {
    if (!_cache.containsKey(key)) return null;
    // Move to end (most recently used)
    final value = _cache.remove(key)!;
    _cache[key] = value;
    return value;
  }

  void put(K key, V value) {
    if (_cache.containsKey(key)) {
      _cache.remove(key);
    } else if (_cache.length >= maxSize) {
      // Remove oldest (first) entry
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = value;
  }

  void clear() => _cache.clear();
}

class InputMethodService {
  static const String ROOT_STRING = "ᡥᡪᡱᡪᢝᡥᡪᡱᡪᢝ";
  static const int FREQUENCY_BOUND = 20; // Lowered to include more common words
  static const int CACHE_SIZE = 100;
  static const int MAX_SUGGESTIONS = 20; // Maximum number of suggestions to return (increased for vowel-skipping scenarios)

  final _lengthKeyBkMap = <int, BurkhardKellerTree>{};
  final _logger = kDebugMode ? Logger(printer: PrettyPrinter(methodCount: 0)) : Logger(printer: PrettyPrinter(methodCount: 0), level: Level.warning);
  final _cache = _LRUCache<String, List<String>>(CACHE_SIZE);
  final _fuzzyCache = _LRUCache<String, List<SuggestWord>>(CACHE_SIZE);

  final wordRepository = MongolWordsRepository();
  final decomposer = Decomposer();
  final letterSplicer = LetterSplicer();
  final keyFilterFactory = KeyFilterFactory();

  Future<void> initialize() async {
    final stopwatch = Stopwatch()..start();

    await DbProvider.instance.initialize();
    await _loadWordsAndBuildTree();

    stopwatch.stop();
    _logger.i('Initialized autocomplete service in ${stopwatch.elapsedMilliseconds}ms');
  }

  Future<void> _loadWordsAndBuildTree() async {
    final maxWordLength =
        await wordRepository.queryMaxLengthByFrequency(FREQUENCY_BOUND);

    int totalRecords = 0;

    for (int wordLength = 1; wordLength <= maxWordLength; wordLength++) {
      final bkTree = BurkhardKellerTree(
        WordEntity.fromString(ROOT_STRING),
      );

      _lengthKeyBkMap[wordLength] = bkTree;

      final wordEntities =
          await wordRepository.queryWordsByLengthAndGtFrequency(
        length: wordLength,
        frequency: FREQUENCY_BOUND,
      );

      totalRecords += wordEntities.length;
      bkTree.addAll(wordEntities);
    }

    _logger.i('Loaded $totalRecords word records');
  }

  Future<List<SuggestWord>> fuzzyMakeWord(
    String inputLatinSequence,
  ) async {
    if (inputLatinSequence.isEmpty) {
      return [];
    }

    // Check cache first
    final cached = _fuzzyCache.get(inputLatinSequence);
    if (cached != null) {
      return cached;
    }

    final decomposedLatinSequences = decomposer.decompose(inputLatinSequence);
    if (decomposedLatinSequences.isEmpty) {
      return [];
    }

    final suggestWordMap = <String, SuggestWord>{};

    // Process each decomposed sequence with BOTH severe and fuzzy modes
    for (final latinSequence in decomposedLatinSequences) {
      final keyFilter = keyFilterFactory.get('${latinSequence.last}-tail');

      // MODE 1: Fuzzy splicing (variations)
      final fuzzyShapeList = letterSplicer.fuzzy(latinSequence);
      for (final ls in fuzzyShapeList) {
        final s = ls.toString(); // Written Mongolian word
        final partSuggestWord = matchInBkMaps(_lengthKeyBkMap, s);

        for (final sw in partSuggestWord) {
          final existing = suggestWordMap[sw.str];
          if (existing != null && existing.score > sw.score) {
            continue;
          }
          if (keyFilter == null || keyFilter.accept(sw.str)) {
            suggestWordMap[sw.str] = sw;
          }
        }
      }

      // MODE 2: Severe splicing (exact forms)
      final severeShapeList = letterSplicer.severe(latinSequence);
      for (final ls in severeShapeList) {
        final s = ls.toString(); // Written Mongolian word (exact)
        final partSuggestWord = matchInBkMaps(_lengthKeyBkMap, s);

        for (final sw in partSuggestWord) {
          final existing = suggestWordMap[sw.str];
          if (existing != null && existing.score > sw.score) {
            continue;
          }
          if (keyFilter == null || keyFilter.accept(sw.str)) {
            suggestWordMap[sw.str] = sw;
          }
        }
      }
    }

    // Sort by score (best first) and take top results
    final suggestWordList = suggestWordMap.values.toList()
      ..sort((o1, o2) => o2.score.compareTo(o1.score));

    // Limit to MAX_SUGGESTIONS
    final limitedList = suggestWordList.take(MAX_SUGGESTIONS).toList();

    // Cache the result
    _fuzzyCache.put(inputLatinSequence, limitedList);

    return limitedList;
  }

  List<String> severeMakeWord(String inputLatinSequence) {
    if (inputLatinSequence.isEmpty) {
      return [];
    }

    final stopwatch = kDebugMode ? (Stopwatch()..start()) : null;

    final decomposedLatinSequences = decomposer.decompose(inputLatinSequence);
    if (decomposedLatinSequences.isEmpty) {
      return [];
    }

    final words = <String>[];
    for (final latinSequence in decomposedLatinSequences) {
      final letterShapeSequenceList = letterSplicer.severe(latinSequence);
      if (letterShapeSequenceList.isEmpty) {
        continue;
      }
      words.addAll(letterShapeSequenceList.map((lss) => lss.toString()));
    }

    if (kDebugMode) {
      stopwatch?.stop();
      _logger.d('severeMakeWord("$inputLatinSequence") completed in ${stopwatch?.elapsedMilliseconds}ms');
    }

    return words;
  }

  Future<List<SuggestWord>> makeWord(String inputLatinSequence, {int maxResults = MAX_SUGGESTIONS}) async {
    if (inputLatinSequence.isEmpty) {
      return [];
    }

    final stopwatch = kDebugMode ? (Stopwatch()..start()) : null;

    // STEP 1: Check if input needs vowel-skipping (full or partial)
    final isConsonantOnly = VowelInserter.isConsonantOnly(inputLatinSequence);
    final needsMoreVowels = VowelInserter.needsMoreVowels(inputLatinSequence);
    final useVowelSkipping = (isConsonantOnly || needsMoreVowels) && inputLatinSequence.length >= 2;

    List<String> latinVariations = [inputLatinSequence];

    if (useVowelSkipping) {
      // STEP 2: Generate top 20 Latin variations for better coverage
      latinVariations = VowelInserter.generateSmartVariations(
        inputLatinSequence,
        maxVariations: 20, // Increased for more comprehensive matching
      );

      if (kDebugMode) {
        _logger.i('=== VOWEL-SKIPPING MODE ===');
        if (isConsonantOnly) {
          _logger.i('Input: "$inputLatinSequence" (full consonant-only)');
        } else if (needsMoreVowels) {
          _logger.i('Input: "$inputLatinSequence" (partial vowel-skipping - needs more vowels)');
        }
        _logger.i('Generated ${latinVariations.length} Latin variations:');
        for (int i = 0; i < latinVariations.length; i++) {
          _logger.i('  ${i + 1}. ${latinVariations[i]}');
        }
      }
    }

    // STEP 3: For EACH Latin variation, use full word logic
    final allSuggestWords = <SuggestWord>[];
    final seenWords = <String, SuggestWord>{}; // Track best score per word

    for (int i = 0; i < latinVariations.length; i++) {
      final variation = latinVariations[i];
      final isOriginalInput = (i == 0); // First variation is always the original

      if (kDebugMode && isConsonantOnly && i < 5) {
        _logger.d('Processing "${variation}"...');
      }

      // STEP 3a: Generate severe matches (exact written forms)
      final severeMatchResult = severeMakeWord(variation);

      // STEP 3b: Generate fuzzy matches (with BK-tree search)
      final fuzzyMatchSuggestResult = await fuzzyMakeWord(variation);

      if (kDebugMode && isConsonantOnly && i < 5) {
        _logger.d('  → Severe: ${severeMatchResult.length}, Fuzzy: ${fuzzyMatchSuggestResult.length} matches');
      }

      // STEP 3c: Collect all unique matches (keep highest frequency)
      for (final sw in fuzzyMatchSuggestResult) {
        final existing = seenWords[sw.str];

        if (existing == null) {
          // New word - add it
          seenWords[sw.str] = sw;
        } else if (sw.frequency > existing.frequency) {
          // Found same word with higher frequency - update
          seenWords[sw.str] = sw;
        }
      }

      // Also check severe matches
      for (final severe in severeMatchResult) {
        if (!seenWords.containsKey(severe)) {
          // For severe matches, we don't have frequency yet - fuzzy matches will provide it
          // Just add as a placeholder - frequency will come from fuzzy matching
          final existing = seenWords[severe];
          if (existing == null) {
            // This will be updated if fuzzy matching finds it with a real frequency
            seenWords[severe] = SuggestWord(severe, severe.length, 0, 0);
          }
        }
      }
    }

    // Convert map to list
    allSuggestWords.addAll(seenWords.values);

    // STEP 4: Sort by frequency ONLY (highest frequency first)
    // All Mongolian words grouped together by frequency
    allSuggestWords.sort((a, b) {
      // Sort ONLY by frequency (higher is better)
      return b.frequency.compareTo(a.frequency);
    });

    // STEP 5: Limit results
    final results = allSuggestWords.take(maxResults).toList();

    if (kDebugMode) {
      stopwatch?.stop();
      if (useVowelSkipping) {
        _logger.i('=== VOWEL-SKIPPING RESULTS ===');
        _logger.i('Processed: ${latinVariations.length} Latin variations');
        _logger.i('Found: ${allSuggestWords.length} unique written words');
        _logger.i('Returning: ${results.length} top suggestions (ranked by frequency)');
        _logger.i('Time: ${stopwatch?.elapsedMilliseconds}ms');

        if (results.isNotEmpty) {
          _logger.i('Top 5 written words:');
          for (int i = 0; i < results.length && i < 5; i++) {
            final sw = results[i];
            _logger.i('  ${i + 1}. ${sw.str} (freq: ${sw.frequency})');
          }
        } else {
          _logger.w('⚠ No matches found!');
        }
      } else {
        _logger.d('makeWord("$inputLatinSequence") completed in ${stopwatch?.elapsedMilliseconds}ms, returning ${results.length}/$maxResults suggestions');
      }
    }

    return results;
  }

  /// Clear all caches (call when memory is low or on demand)
  void clearCache() {
    _cache.clear();
    _fuzzyCache.clear();
    if (kDebugMode) _logger.i('Caches cleared');
  }
}
