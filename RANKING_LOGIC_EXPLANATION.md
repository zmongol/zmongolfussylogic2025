# Computer Reasoning Logic for Mongol Autocomplete

## Overview
This document explains how the autocomplete system ranks and presents Mongolian word suggestions to users.

## Ranking Algorithm

### Primary Ranking Factor: DATABASE FREQUENCY

**The system ranks ALL suggestions SOLELY by their database frequency (highest to lowest).**

### What is Database Frequency?

Database frequency is a numeric value stored in the SQLite database that represents how commonly a word appears in real Mongolian language texts.

- **Higher frequency = More common word in actual usage**
- **Lower frequency = Less common word**

Example frequencies:
- Common words (like "монгол" - Mongolia): frequency 500-1000+
- Moderately common words: frequency 50-500
- Rare words: frequency 20-50
- Very rare words: frequency < 20

## Processing Pipeline

### Step 1: Input Processing
When you type Latin characters (e.g., "mongol"), the system:
1. Detects if vowels are missing (vowel-skipping mode)
2. Generates Latin variations if needed (e.g., "mongol", "monggol", "mongolai")

### Step 2: Matching Process
For each Latin variation, the system:
1. **Severe matching**: Creates exact written Mongolian forms
2. **Fuzzy matching**: Uses BK-tree to find similar words with Levenshtein distance
3. Queries the database to get word frequency

### Step 3: Deduplication
- If the same Mongolian word appears multiple times through different paths
- **The system keeps the entry with the HIGHEST frequency**

### Step 4: Sorting
All unique words are sorted by:
```dart
// Sort by frequency ONLY (higher frequency first)
allSuggestWords.sort((a, b) => b.frequency.compareTo(a.frequency));
```

**No other factors** (Levenshtein distance, Jaro-Winkler score, etc.) affect the final ranking.

### Step 5: Display
The top N results (default: 20) are shown with:
- Rank number (1, 2, 3...)
- Mongolian script word
- **Database frequency** (e.g., "Freq: 542")

## Why Frequency-Only Ranking?

The decision to rank purely by frequency is intentional:

1. **Predictability**: Users see the most common words first
2. **Language accuracy**: Common words are more likely to be what users intend
3. **Simplicity**: Clear, explainable logic
4. **Speed**: Single-factor sorting is fast

## UI Display

The example app now shows:

```
Computer Reasoning Logic
────────────────────────
Suggestions are ranked by DATABASE FREQUENCY (higher = more common word).

The frequency number shows how often each word appears in the Mongolian
language corpus. Words with higher frequency are ranked first because they
are more commonly used in real text.
```

Each suggestion displays:
```
   [1]
   ᠮᠣᠩᠭᠣᠯ
Freq: 542
```

## Code References

- **Ranking logic**: `lib/mongol_autocomplete_service.dart:285-288`
- **Frequency fetching**: `lib/data/mongol_words_repository.dart:35-43`
- **UI display**: `example/lib/main.dart:279-286`

## Technical Details

### SuggestWord Model
Each suggestion contains:
- `str`: The Mongolian word (String)
- `length`: Word length (int)
- `frequency`: Database frequency (int) ← **Used for ranking**
- `levenshteinD`: Edit distance (int)
- `jaroWinklerScore`: Similarity score (double)
- `frequencyScore`: Normalized frequency (double)
- `levenshteinScore`: Normalized distance (double)
- `score`: Combined score (double)

**Important**: Although multiple scores exist, only `frequency` is used for final ranking.

### Frequency Lookup
For "severe" (exact) matches:
```dart
final wordEntity = await wordRepository.queryWordByString(word);
final frequency = wordEntity?.frequency ?? 0;
```

For "fuzzy" matches from BK-tree:
- Frequencies are already embedded in the BK-tree nodes
- Retrieved during tree traversal

## Summary

**The computer's reasoning is simple and transparent:**
1. Find all matching Mongolian words
2. Look up each word's frequency in the database
3. Sort by frequency (highest first)
4. Show the top N results

This ensures users always see the most commonly used words first, making the autocomplete practical and predictable.
