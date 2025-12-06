# Debug Guide: Vowel-Skipping Feature

## How to Test with Debug Output

The vowel-skipping feature now has comprehensive logging to show exactly what happens at each step.

### Step 1: Run the App

```bash
cd example
flutter run
```

### Step 2: Type a Consonant-Only Input

Try these examples:
- **"tl"**
- **"mgl"**
- **"hmn"**

### Step 3: Watch the Console Output

You should see detailed debug output like this:

```
=== VOWEL-SKIPPING DETECTED ===
Input: "tl" (consonant-only)
Generated 30 Latin variations:
  1. tl
  2. tala
  3. tola
  4. tula
  5. tale
  6. tole
  7. tule
  8. tali
  9. toli
  10. tuli
  ... and 20 more

Processing variation #1: "tl"
  ✓ Decomposed into 2 sequences
  ✓ Found 3 matches for "tl"

Processing variation #2: "tala"
  ✓ Decomposed into 3 sequences
  ✓ Found 5 matches for "tala"

Processing variation #3: "tola"
  ✓ Decomposed into 3 sequences
  ✓ Found 4 matches for "tola"

Processing variation #4: "tula"
  ✓ Decomposed into 3 sequences
  ✓ Found 6 matches for "tula"

Processing variation #5: "tale"
  ✓ Decomposed into 3 sequences
  ✓ Found 2 matches for "tale"

=== VOWEL-SKIPPING RESULTS ===
Input: "tl"
Processed: 30 variations
Found: 18 unique matches
Returning: 18 top suggestions
Time: 245ms
Via vowel-insertion: 15 matches

Top 5 suggestions:
  1. ᠲᠠᠯᠠ (freq: 850, score: 0.923)
  2. ᠲᠣᠯᠠ (freq: 720, score: 0.915)
  3. ᠲᠤᠯᠠ (freq: 680, score: 0.908)
  4. ᠲᠣᠯᠢ (freq: 550, score: 0.895)
  5. ᠲᠤᠯᠤ (freq: 480, score: 0.887)
```

## What Each Section Means

### Section 1: Detection
```
=== VOWEL-SKIPPING DETECTED ===
Input: "tl" (consonant-only)
```
✅ The system detected that "tl" has no vowels and will use vowel insertion.

### Section 2: Variation Generation
```
Generated 30 Latin variations:
  1. tl
  2. tala
  3. tola
  ...
```
✅ The system generated 30 possible Latin words by inserting vowels.
These are the "letter-stage suggestions" you mentioned.

### Section 3: Processing Each Variation
```
Processing variation #2: "tala"
  ✓ Decomposed into 3 sequences
  ✓ Found 5 matches for "tala"
```
✅ Each Latin variation ("tala") is:
1. Decomposed into letter sequences
2. Converted to Mongolian script
3. Searched in the word bank (BK-tree)
4. Matches are collected

### Section 4: Final Results
```
=== VOWEL-SKIPPING RESULTS ===
Found: 18 unique matches
Top 5 suggestions:
  1. ᠲᠠᠯᠠ (tala)
  2. ᠲᠣᠯᠠ (tola)
  3. ᠲᠤᠯᠠ (tula)
  ...
```
✅ Results are ranked by:
1. **Score** (primary): How well they match
2. **Frequency** (secondary): How common the word is

## Expected Output for Each Test

### Test 1: "tl"

**Expected Latin variations:**
- tala, tola, tula, tale, tole, tule, tali, toli, tuli, tili

**Expected Mongolian results:**
- ᠲᠠᠯᠠ (tala)
- ᠲᠣᠯᠠ (tola)
- ᠲᠤᠯᠠ (tula)
- ᠲᠣᠯᠢ (toli)

### Test 2: "mgl"

**Expected Latin variations:**
- magal, mogol, mugal, mongol, mangal, megol, migol

**Expected Mongolian results:**
- ᠮᠣᠩᠭᠣᠯ (monggol)
- ᠮᠣᠩᠭᠣᠯ (mongol)
- ᠮᠠᠩᠭᠠᠯ (mangal)

### Test 3: "hmn"

**Expected Latin variations:**
- haman, homon, humun, heman, himon

**Expected Mongolian results:**
- ᡥᡠᠮᡠᠨ (humun)
- ᡥᠠᠮᠠᠨ (haman)

## Troubleshooting

### Issue 1: "⚠ Failed to decompose"

```
Processing variation #2: "tala"
  ⚠ Failed to decompose "tala"
```

**Possible causes:**
1. The decomposer doesn't recognize the letter combination
2. Invalid characters in the variation

**Solution:**
- Check if all letters in "tala" are in the keyboard layout
- Verify the decomposer supports these letter combinations

### Issue 2: "⚠ No matches found!"

```
=== VOWEL-SKIPPING RESULTS ===
Found: 0 unique matches
⚠ No matches found! Check if words exist in database.
```

**Possible causes:**
1. Words don't exist in the database
2. FREQUENCY_BOUND is too high (filtering out words)
3. Decomposition is producing wrong Mongolian script

**Solutions:**

**A) Lower FREQUENCY_BOUND:**
```dart
// In mongol_autocomplete_service.dart:49
static const int FREQUENCY_BOUND = 30; // Was 44
```

**B) Check database:**
```bash
# Check if database has words
cd example
flutter run
# Type a known common word like "mongol" to verify database works
```

**C) Add test logging:**
```dart
// In mongol_autocomplete_service.dart, after line 175
_logger.d('  Mongolian script: $s');
```

### Issue 3: Found matches but wrong words

```
Top 5 suggestions:
  1. ᠲᠯ (tl) - not what we want
  2. ᠲᠠᠯ (tal) - close but missing vowel
```

**Possible causes:**
1. Scoring favors exact matches over vowel-inserted matches
2. Fuzzy tolerance too low

**Solutions:**

**A) Boost skeleton match scores:**
```dart
// In score_marker.dart:88
if (sw.isSkeletonMatch) {
  sw.score += sw.skeletonSimilarity * 0.5; // Was 0.3
}
```

**B) Increase fuzzy tolerance:**
```dart
// In bk_tree_matcher_main.dart:16
int fuzzyTolerance = (n / 1.5).ceil(); // Was (n / 2)
```

## How the Flow Works (Step by Step)

```
┌─────────────────────────────────────────────────────────┐
│ User types: "tl"                                       │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│ STEP 1: Detect consonant-only                         │
│ → isConsonantOnly("tl") = true                        │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│ STEP 2: Generate Latin variations (vowel insertion)   │
│ → ["tl", "tala", "tola", "tula", "tale", ...]         │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│ STEP 3: Process each variation                        │
│ For "tala":                                            │
│   3a. Decompose → [t, a, l, a]                        │
│   3b. Convert to Mongolian → ᠲᠠᠯᠠ                      │
│   3c. Search word bank → Found matches                 │
│   3d. Add to results                                   │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│ STEP 4: Sort by score + frequency                     │
│ → Best matches first                                   │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│ STEP 5: Return top 20 suggestions                     │
│ → Display to user                                      │
└─────────────────────────────────────────────────────────┘
```

## What to Check

1. **✅ Is consonant-only detected?**
   - Look for: `=== VOWEL-SKIPPING DETECTED ===`

2. **✅ Are variations generated?**
   - Look for: `Generated 30 Latin variations:`
   - Check if "tala", "tola", "tula" are in the list

3. **✅ Are variations decomposed?**
   - Look for: `✓ Decomposed into X sequences`
   - If you see `⚠ Failed to decompose`, that's a problem

4. **✅ Are matches found?**
   - Look for: `✓ Found X matches for "tala"`
   - If always 0, check database and FREQUENCY_BOUND

5. **✅ Are results returned?**
   - Look for: `Returning: X top suggestions`
   - Check if they're the expected Mongolian words

## Next Steps

After running the tests:

1. **If it works:** Share the console output showing the results
2. **If it doesn't work:** Share the console output showing where it fails
3. **If no output:** Make sure you're running in debug mode

This detailed logging will help us pinpoint exactly where the issue is!
