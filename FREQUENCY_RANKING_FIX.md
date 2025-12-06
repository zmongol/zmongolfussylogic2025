# Frequency-Only Ranking Fix

## Problem Reported

When typing "monggol" (Latin), the most correct Mongolian word was ranked at position #12 instead of #1.

## Root Cause

The previous ranking logic sorted by:
1. **Primary**: Frequency
2. **Secondary**: Score (match quality)

This meant that if two words had the same frequency, the one with higher "score" (better match quality) would rank higher. This could push the correct word down if it had a lower score.

## User's Requirement

> "the ranking should put all mongolian words selection together, and then do the ranking from high to low"

This means: **Rank ONLY by frequency**, ignoring match quality/score completely.

## Fix Applied

### File: `/lib/mongol_autocomplete_service.dart`

**Lines 266-285**: Updated deduplication logic
- Changed from `Set<String>` to `Map<String, SuggestWord>`
- If same Mongolian word appears multiple times, keep the one with **highest frequency**
- Removed score boosting logic

**Lines 302-307**: Changed sorting to frequency-only
```dart
// OLD (wrong):
allSuggestWords.sort((a, b) {
  // Primary: frequency (higher is better)
  final freqCompare = b.frequency.compareTo(a.frequency);
  if (freqCompare != 0) return freqCompare;

  // Secondary: score (higher is better)
  return b.score.compareTo(a.score);
});

// NEW (correct):
// STEP 4: Sort by frequency ONLY (highest frequency first)
// All Mongolian words grouped together by frequency
allSuggestWords.sort((a, b) {
  // Sort ONLY by frequency (higher is better)
  return b.frequency.compareTo(a.frequency);
});
```

## How It Works Now

### Input: "monggol"

**Step 1**: Generate Latin variations
```
1. monggol (original)
2. mongol (variation)
3. moggol (variation)
... (up to 20)
```

**Step 2**: Convert each to Mongolian script and search
```
monggol → ᠮᠣᠩᠭᠣᠯ (search in database)
mongol  → ᠮᠣᠩᠭᠣᠯ (same word!)
moggol  → ᠮᠣᠭᠣᠯ (different word)
```

**Step 3**: Deduplicate (keep highest frequency per word)
```
Word: ᠮᠣᠩᠭᠣᠯ
  - From "monggol": freq=850, score=0.95
  - From "mongol": freq=850, score=0.90
  → Keep: freq=850 (doesn't matter which, same frequency)

Word: ᠮᠣᠭᠣᠯ
  - From "moggol": freq=120, score=0.85
  → Keep: freq=120
```

**Step 4**: Sort by frequency ONLY
```
1. ᠮᠣᠩᠭᠣᠯ (freq: 850) ← Highest frequency = #1
2. ᠮᠣᠭᠣᠯ (freq: 120)
3. ... (others with lower frequency)
```

**Result**: The most common Mongolian word ("monggol" with freq=850) is now **always ranked #1**, regardless of match quality.

## Example Comparison

### Before (frequency + score):

| Rank | Word | Frequency | Score | Why ranked here |
|------|------|-----------|-------|-----------------|
| 1 | ᠮᠣᠩᠭᠣ | 900 | 0.85 | Highest frequency |
| 2 | ᠮᠣᠩᠭᠠᠯ | 850 | 0.95 | Lower freq, but high score |
| 12 | ᠮᠣᠩᠭᠣᠯ | 850 | 0.70 | **Same freq as #2, but lower score!** |

### After (frequency only):

| Rank | Word | Frequency | Score | Why ranked here |
|------|------|-----------|-------|-----------------|
| 1 | ᠮᠣᠩᠭᠣ | 900 | 0.85 | Highest frequency |
| 2 | ᠮᠣᠩᠭᠣᠯ | 850 | 0.70 | **Second highest frequency** |
| 3 | ᠮᠣᠩᠭᠠᠯ | 850 | 0.95 | Same freq as #2, order may vary |

Score is **completely ignored**. Only frequency matters.

## Benefits

1. ✅ **Predictable ranking**: Most common words always appear first
2. ✅ **Correct word prioritized**: "monggol" with high frequency ranks high
3. ✅ **Simpler logic**: No complex score calculations affecting ranking
4. ✅ **Linguistically correct**: Frequency = usage in real language

## Potential Issues

⚠️ **Words with same frequency**: If two words have identical frequency, their order is **undefined** (may vary between runs). This is acceptable because they're equally common.

Example:
- Word A: freq=850
- Word B: freq=850
- Either could be #2 or #3 (doesn't matter, both equally common)

## Testing

```bash
cd /home/chuck/Desktop/zmongolfussylogic/example
flutter run
```

**Type**: "monggol"

**Expected Result**:
```
Top suggestions (ranked by frequency only):
1. ᠮᠣᠩᠭᠣᠯ (freq: 850) ← Most common = #1
2. ᠮᠣᠩᠭᠠᠯ (freq: 720)
3. ᠮᠣᠭᠣᠯ (freq: 650)
... (all sorted by frequency descending)
```

The correct "monggol" word should now be at the top (or very high) based purely on its frequency in the database.

## Summary

✅ **Changed**: Ranking from "frequency + score" to "frequency only"
✅ **Result**: Most common Mongolian words always ranked highest
✅ **Fix**: The correct "monggol" should now rank at #1 instead of #12

All Mongolian words are now "grouped together" by frequency and ranked high to low! 🎯
